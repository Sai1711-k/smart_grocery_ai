// API route: /api/orders — CRUD for orders (stage-validated)
import { NextRequest, NextResponse } from 'next/server';
import { supabaseAdmin } from '@/lib/supabase-server';

const ALLOWED_TRANSITIONS: Record<string, string[]> = {
  pending: ['accepted', 'cancelled'],
  accepted: ['packing', 'cancelled'],
  packing: ['out_for_delivery'],
  out_for_delivery: ['delivered'],
  delivered: [],
  cancelled: [],
};

const normalizeStatus = (raw?: string | null) => {
  const s = (raw || 'pending').toLowerCase().trim();
  if (s === 'confirmed') return 'accepted';
  if (s === 'processing' || s === 'preparing') return 'packing';
  if (s === 'shipped') return 'out_for_delivery';
  return s;
};

// GET /api/orders — list all orders or fetch single order
export async function GET(request: NextRequest) {
  const { searchParams } = new URL(request.url);
  const status = searchParams.get('status');
  const orderId = searchParams.get('id');

  try {
    if (orderId) {
      const isUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(orderId);
      const { data: order, error } = await supabaseAdmin
        .from('orders')
        .select('*')
        .eq(isUuid ? 'id' : 'order_number', orderId)
        .single();

      if (error) throw error;

      const { data: items } = await supabaseAdmin
        .from('order_items')
        .select('*')
        .eq('order_id', order.id);

      return NextResponse.json({
        success: true,
        data: { ...order, status: normalizeStatus(order.status), items: items || [] },
      });
    }

    let query = supabaseAdmin
      .from('orders')
      .select('*, order_items(*)')
      .order('created_at', { ascending: false })
      .limit(100);

    if (status) {
      query = query.eq('status', status);
    }

    const { data, error } = await query;
    if (error) throw error;

    const normalized = (data || []).map((o: any) => ({
      ...o,
      status: normalizeStatus(o.status),
      items: o.order_items || [],
    }));
    return NextResponse.json({ success: true, data: normalized });
  } catch (error: any) {
    return NextResponse.json({ success: false, error: error.message }, { status: 500 });
  }
}

// POST /api/orders — create a new order (always starts in 'pending')
export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const orderNumber =
      body.order_number || `ORD-${new Date().getFullYear()}-${Math.floor(1000 + Math.random() * 9000)}`;

    const rawItems = Array.isArray(body.items) ? body.items : Array.isArray(body.cartItems) ? body.cartItems : [];
    const normalizedItems = rawItems.map((item: any) => {
      const qty = Math.max(1, Number(item.quantity ?? 1));
      const unitPrice = Number(item.unit_price ?? item.price ?? 0);
      return {
        product_name: item.product_name || item.name || 'Grocery Item',
        product_image: item.product_image || item.image_url || '',
        quantity: qty,
        unit_price: unitPrice,
        total_price: Number(item.total_price ?? unitPrice * qty),
      };
    });

    const subtotal = Number(
      body.subtotal ?? normalizedItems.reduce((sum: number, item: any) => sum + item.total_price, 0)
    );
    const tax = Number(body.tax ?? Math.round(subtotal * 0.05));
    const deliveryFee = Number(body.delivery_fee ?? body.deliveryFee ?? (subtotal >= 499 ? 0 : 40));

    const { data: order, error: orderError } = await supabaseAdmin
      .from('orders')
      .insert({
        order_number: orderNumber,
        user_id: body.user_id || null,
        customer_name: body.customer_name || body.customerName || 'Guest',
        customer_email: (body.customer_email || body.customerEmail || '').toLowerCase(),
        customer_phone: body.customer_phone || body.customerPhone || '',
        delivery_address: body.delivery_address || body.deliveryAddress || '123 Smart Grocery Lane, Bangalore 560001',
        subtotal,
        tax,
        delivery_fee: deliveryFee,
        total_amount: Number(body.total_amount ?? body.totalAmount ?? subtotal + tax + deliveryFee),
        payment_method: body.payment_method || body.paymentMethod || 'UPI',
        status: 'pending',
      })
      .select()
      .single();

    if (orderError) throw orderError;

    if (normalizedItems.length > 0) {
      await supabaseAdmin.from('order_items').insert(
        normalizedItems.map((it: any) => ({
          order_id: order.id,
          product_name: it.product_name,
          product_image: it.product_image,
          quantity: it.quantity,
          unit_price: it.unit_price,
          total_price: it.total_price,
        }))
      );
    }

    return NextResponse.json(
      { success: true, order_id: order.id, data: { ...order, items: normalizedItems } },
      { status: 201 }
    );
  } catch (error: any) {
    return NextResponse.json({ success: false, error: error.message }, { status: 500 });
  }
}

// PATCH /api/orders — stage-validated status update
export async function PATCH(request: NextRequest) {
  try {
    const body = await request.json();
    const { id, status, partner_name, partner_phone, partner_id, partner_lat, partner_lng } = body;

    if (!id || !status) {
      return NextResponse.json({ success: false, error: 'Missing id or status' }, { status: 400 });
    }

    const isUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id);
    const { data: existing, error: fetchErr } = await supabaseAdmin
      .from('orders')
      .select('*')
      .eq(isUuid ? 'id' : 'order_number', id)
      .single();

    if (fetchErr || !existing) {
      return NextResponse.json({ success: false, error: 'Order not found' }, { status: 404 });
    }

    const current = normalizeStatus(existing.status);
    const target = normalizeStatus(status);
    if (current !== target) {
      const allowed = ALLOWED_TRANSITIONS[current] || [];
      if (!allowed.includes(target)) {
        return NextResponse.json(
          { success: false, error: `Invalid transition from '${current}' to '${target}'` },
          { status: 400 }
        );
      }
    }

    const now = new Date().toISOString();
    const updateData: any = { status: target, updated_at: now };

    if (target === 'accepted') {
      updateData.accepted_at = existing.accepted_at || now;
      updateData.delivery_partner_id = partner_id || existing.delivery_partner_id || 'partner-live-1';
      updateData.delivery_partner_name = partner_name || existing.delivery_partner_name || 'Delivery Partner';
      updateData.delivery_partner_phone = partner_phone || existing.delivery_partner_phone || '+91 98765 43210';
    } else if (target === 'packing') {
      updateData.packed_at = existing.packed_at || now;
    } else if (target === 'out_for_delivery') {
      updateData.out_for_delivery_at = existing.out_for_delivery_at || now;
      if (typeof partner_lat === 'number') updateData.partner_lat = partner_lat;
      if (typeof partner_lng === 'number') updateData.partner_lng = partner_lng;
    } else if (target === 'delivered') {
      updateData.delivered_at = existing.delivered_at || now;
    }

    const { data, error } = await supabaseAdmin
      .from('orders')
      .update(updateData)
      .eq('id', existing.id)
      .select()
      .single();

    if (error) throw error;

    return NextResponse.json({ success: true, data });
  } catch (error: any) {
    return NextResponse.json({ success: false, error: error.message }, { status: 500 });
  }
}
