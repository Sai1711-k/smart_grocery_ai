import { EventEmitter } from 'events';
import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import { supabaseAdmin } from '../config/supabase';

export type OrderStage =
  | 'pending'
  | 'accepted'
  | 'packing'
  | 'out_for_delivery'
  | 'delivered'
  | 'cancelled';

export const STAGE_SEQUENCE: OrderStage[] = [
  'pending',
  'accepted',
  'packing',
  'out_for_delivery',
  'delivered',
];

export const STAGE_TRANSITIONS: Record<OrderStage, OrderStage[]> = {
  pending: ['accepted', 'cancelled'],
  accepted: ['packing', 'cancelled'],
  packing: ['out_for_delivery'],
  out_for_delivery: ['delivered'],
  delivered: [],
  cancelled: [],
};

export interface OrderRecord {
  id: string;
  order_number: string;
  user_id?: string | null;
  customer_name: string;
  customer_email: string;
  customer_phone?: string;
  delivery_address: string;
  payment_method: string;
  razorpay_payment_id?: string;
  razorpay_order_id?: string;
  subtotal: number;
  tax: number;
  delivery_fee: number;
  total_amount: number;
  status: OrderStage;
  delivery_partner_id?: string | null;
  delivery_partner_name?: string | null;
  delivery_partner_phone?: string | null;
  partner_lat?: number | null;
  partner_lng?: number | null;
  created_at: string;
  updated_at?: string;
  accepted_at?: string | null;
  packed_at?: string | null;
  out_for_delivery_at?: string | null;
  delivered_at?: string | null;
  items: any[];
}

export function normalizeOrderStatus(raw?: string | null): OrderStage {
  const s = (raw || 'pending').toLowerCase().trim();
  if (s === 'confirmed') return 'accepted';
  if (s === 'processing' || s === 'preparing' || s === 'packed') return 'packing';
  if (s === 'shipped' || s === 'on_the_way' || s === 'en_route') return 'out_for_delivery';
  if (s === 'accepted' || s === 'packing' || s === 'out_for_delivery' || s === 'delivered' || s === 'cancelled') {
    return s;
  }
  return 'pending';
}

const isUuid = (val?: string | null): boolean =>
  Boolean(val && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(val));

const LOCAL_ORDERS_FILE = path.join(process.cwd(), '.local-orders.json');

function loadLocalOrders(): Map<string, OrderRecord> {
  const map = new Map<string, OrderRecord>();
  try {
    if (fs.existsSync(LOCAL_ORDERS_FILE)) {
      const parsed = JSON.parse(fs.readFileSync(LOCAL_ORDERS_FILE, 'utf8'));
      if (Array.isArray(parsed)) {
        for (const row of parsed) {
          if (row?.id) map.set(row.id, normalizeRecord(row));
        }
      }
    }
  } catch (err: any) {
    console.warn('[Orders] Could not load local cache:', err.message);
  }
  return map;
}

function saveLocalOrders(map: Map<string, OrderRecord>) {
  try {
    const arr = Array.from(map.values()).slice(0, 500);
    fs.writeFileSync(LOCAL_ORDERS_FILE, JSON.stringify(arr, null, 2), 'utf8');
  } catch (err: any) {
    console.warn('[Orders] Could not persist local cache:', err.message);
  }
}

function normalizeRecord(row: any): OrderRecord {
  const items = Array.isArray(row.items)
    ? row.items
    : Array.isArray(row.order_items)
    ? row.order_items
    : [];

  return {
    id: String(row.id),
    order_number: String(row.order_number || row.orderNumber || row.id),
    user_id: row.user_id || null,
    customer_name: row.customer_name || row.customerName || 'Customer',
    customer_email: (row.customer_email || row.customerEmail || '').toLowerCase(),
    customer_phone: row.customer_phone || row.customerPhone || '',
    delivery_address: row.delivery_address || row.deliveryAddress || '123 Smart Grocery Lane, Bangalore',
    payment_method: row.payment_method || row.paymentMethod || 'Online Payment',
    razorpay_payment_id: row.razorpay_payment_id,
    razorpay_order_id: row.razorpay_order_id,
    subtotal: Number(row.subtotal ?? row.total_amount ?? 0),
    tax: Number(row.tax ?? 0),
    delivery_fee: Number(row.delivery_fee ?? row.deliveryFee ?? 40),
    total_amount: Number(row.total_amount ?? row.totalAmount ?? row.total ?? 0),
    status: normalizeOrderStatus(row.status),
    delivery_partner_id: row.delivery_partner_id || null,
    delivery_partner_name: row.delivery_partner_name || null,
    delivery_partner_phone: row.delivery_partner_phone || null,
    partner_lat: row.partner_lat !== undefined && row.partner_lat !== null ? Number(row.partner_lat) : null,
    partner_lng: row.partner_lng !== undefined && row.partner_lng !== null ? Number(row.partner_lng) : null,
    created_at: row.created_at || new Date().toISOString(),
    updated_at: row.updated_at || row.created_at || new Date().toISOString(),
    accepted_at: row.accepted_at || null,
    packed_at: row.packed_at || null,
    out_for_delivery_at: row.out_for_delivery_at || null,
    delivered_at: row.delivered_at || null,
    items: items.map((it: any) => ({
      product_id: it.product_id || null,
      product_name: it.product_name || it.name || 'Grocery Item',
      product_image: it.product_image || it.image_url || '',
      quantity: Number(it.quantity ?? 1),
      unit_price: Number(it.unit_price ?? it.price ?? 0),
      total_price: Number(it.total_price ?? Number(it.unit_price ?? it.price ?? 0) * Number(it.quantity ?? 1)),
    })),
  };
}

class OrderRealtimeBus extends EventEmitter {}

export const orderEventsBus = new OrderRealtimeBus();
orderEventsBus.setMaxListeners(200);

const localOrderStore = loadLocalOrders();

export function emitOrderUpdate(eventType: string, order: OrderRecord) {
  const payload = { type: eventType, order, timestamp: new Date().toISOString() };
  orderEventsBus.emit(`order:${order.id}`, payload);
  if (order.order_number) {
    orderEventsBus.emit(`order:${order.order_number}`, payload);
  }
  orderEventsBus.emit('delivery:all', payload);
}

export class OrderWorkflowService {
  static async createOrder(input: any, authUser?: any): Promise<OrderRecord> {
    const rawItems = Array.isArray(input.cartItems)
      ? input.cartItems
      : Array.isArray(input.items)
      ? input.items
      : [];

    const normalizedItems = rawItems.map((it: any) => {
      const qty = Math.max(1, Number(it.quantity ?? 1));
      const unitPrice = Number(it.unit_price ?? it.price ?? 0);
      return {
        product_id: isUuid(it.product_id) ? it.product_id : null,
        provider_id: isUuid(it.provider_id) ? it.provider_id : null,
        product_name: it.product_name || it.name || 'Grocery Item',
        product_image: it.product_image || it.image_url || '',
        quantity: qty,
        unit_price: unitPrice,
        total_price: Number(it.total_price ?? unitPrice * qty),
      };
    });

    const computedSubtotal = normalizedItems.reduce((s: number, i: any) => s + i.total_price, 0);
    const subtotal = Number(input.subtotal ?? computedSubtotal);
    const deliveryFee = Number(input.deliveryFee ?? input.delivery_fee ?? (subtotal >= 499 ? 0 : 40));
    const tax = Number(input.tax ?? Math.round(subtotal * 0.05));
    const totalAmount = Number(input.totalAmount ?? input.total_amount ?? subtotal + tax + deliveryFee);

    const now = new Date().toISOString();
    const orderNumber =
      input.order_number && String(input.order_number).startsWith('ORD-')
        ? String(input.order_number)
        : `ORD-${Date.now().toString().slice(-6)}-${Math.floor(10 + Math.random() * 89)}`;

    const userEmail = (input.customerEmail || input.customer_email || authUser?.email || 'customer@smartgrocery.app').toLowerCase();
    const customerName =
      input.customerName ||
      input.customer_name ||
      authUser?.user_metadata?.full_name ||
      userEmail.split('@')[0];

    const dbUserId = isUuid(authUser?.id) ? authUser.id : null;
    const orderUuid = isUuid(input.id) ? input.id : crypto.randomUUID();

    let createdRecord: OrderRecord = {
      id: orderUuid,
      order_number: orderNumber,
      user_id: dbUserId,
      customer_name: customerName,
      customer_email: userEmail,
      customer_phone: input.customerPhone || input.customer_phone || authUser?.phone || '',
      delivery_address: input.deliveryAddress || input.delivery_address || '123 Smart Grocery Lane, Tech Park',
      payment_method: input.paymentMethod || input.payment_method || 'Online Payment',
      razorpay_payment_id: input.razorpay_payment_id,
      razorpay_order_id: input.razorpay_order_id,
      subtotal,
      tax,
      delivery_fee: deliveryFee,
      total_amount: totalAmount,
      status: 'pending',
      delivery_partner_id: null,
      delivery_partner_name: null,
      delivery_partner_phone: null,
      partner_lat: null,
      partner_lng: null,
      created_at: now,
      updated_at: now,
      accepted_at: null,
      packed_at: null,
      out_for_delivery_at: null,
      delivered_at: null,
      items: normalizedItems,
    };

    try {
      const insertRow: any = {
        id: orderUuid,
        order_number: orderNumber,
        user_id: dbUserId,
        customer_name: createdRecord.customer_name,
        customer_email: createdRecord.customer_email,
        customer_phone: createdRecord.customer_phone,
        delivery_address: createdRecord.delivery_address,
        subtotal,
        tax,
        delivery_fee: deliveryFee,
        total_amount: totalAmount,
        payment_method: createdRecord.payment_method,
        status: 'pending',
        created_at: now,
        updated_at: now,
      };

      const { data: insertedOrder, error: insertErr } = await supabaseAdmin
        .from('orders')
        .insert(insertRow)
        .select('*')
        .single();

      if (insertErr) {
        console.warn('[Orders] Supabase insert note (using local store fallback too):', insertErr.message);
      } else if (insertedOrder) {
        createdRecord = normalizeRecord({ ...createdRecord, ...insertedOrder, items: normalizedItems });
        if (normalizedItems.length > 0) {
          const dbItems = normalizedItems.map((it: any) => ({
            order_id: insertedOrder.id,
            product_id: it.product_id,
            provider_id: it.provider_id,
            product_name: it.product_name,
            product_image: it.product_image,
            quantity: it.quantity,
            unit_price: it.unit_price,
            total_price: it.total_price,
          }));
          const { error: itemsErr } = await supabaseAdmin.from('order_items').insert(dbItems);
          if (itemsErr) {
            console.warn('[Orders] Supabase order_items insert warning:', itemsErr.message);
          }
        }
      }
    } catch (err: any) {
      console.warn('[Orders] Supabase insert exception:', err.message);
    }

    localOrderStore.set(createdRecord.id, createdRecord);
    saveLocalOrders(localOrderStore);
    emitOrderUpdate('order_created', createdRecord);
    return createdRecord;
  }

  static async getOrder(idOrNumber: string): Promise<OrderRecord | null> {
    if (!idOrNumber) return null;

    // 1. Check Supabase DB first for latest truth
    try {
      const col = isUuid(idOrNumber) ? 'id' : 'order_number';
      const { data: orderRow, error } = await supabaseAdmin
        .from('orders')
        .select('*, order_items(*)')
        .eq(col, idOrNumber)
        .maybeSingle();

      if (!error && orderRow) {
        const merged = normalizeRecord({
          ...localOrderStore.get(orderRow.id),
          ...orderRow,
          items: orderRow.order_items?.length ? orderRow.order_items : localOrderStore.get(orderRow.id)?.items || [],
        });
        localOrderStore.set(merged.id, merged);
        saveLocalOrders(localOrderStore);
        return merged;
      }
    } catch (err: any) {
      console.warn('[Orders] Supabase single fetch fallback:', err.message);
    }

    // 2. Fallback to local persistent cache
    if (localOrderStore.has(idOrNumber)) {
      return localOrderStore.get(idOrNumber)!;
    }
    for (const o of localOrderStore.values()) {
      if (o.order_number === idOrNumber) return o;
    }
    return null;
  }

  static async getUserHistory(user: any): Promise<OrderRecord[]> {
    const email = (user?.email || '').toLowerCase();
    const uid = user?.id;
    const isAdmin = user?.user_metadata?.role === 'admin' || email === 'sai17042004@gmail.com';
    const byId = new Map<string, OrderRecord>();

    try {
      let query = supabaseAdmin
        .from('orders')
        .select('*, order_items(*)')
        .order('created_at', { ascending: false })
        .limit(100);

      if (!isAdmin) {
        if (isUuid(uid) && email) {
          query = query.or(`user_id.eq.${uid},customer_email.eq.${email}`);
        } else if (isUuid(uid)) {
          query = query.eq('user_id', uid);
        } else if (email) {
          query = query.eq('customer_email', email);
        }
      }

      const { data, error } = await query;
      if (!error && Array.isArray(data)) {
        for (const row of data) {
          const cached = localOrderStore.get(row.id);
          const norm = normalizeRecord({
            ...cached,
            ...row,
            items: row.order_items?.length ? row.order_items : cached?.items || [],
          });
          byId.set(norm.id, norm);
        }
      }
    } catch (err: any) {
      console.warn('[Orders] Supabase history fetch warning:', err.message);
    }

    for (const o of localOrderStore.values()) {
      const matchesUser =
        isAdmin ||
        (uid && o.user_id === uid) ||
        (email && o.customer_email.toLowerCase() === email);
      if (matchesUser && !byId.has(o.id)) {
        byId.set(o.id, o);
      }
    }

    return Array.from(byId.values()).sort(
      (a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime()
    );
  }

  static async getDeliveryQueue(): Promise<{
    pending: OrderRecord[];
    active: OrderRecord[];
    completed: OrderRecord[];
    orders: OrderRecord[];
  }> {
    const byId = new Map<string, OrderRecord>();

    try {
      const { data, error } = await supabaseAdmin
        .from('orders')
        .select('*, order_items(*)')
        .order('created_at', { ascending: false })
        .limit(100);

      if (!error && Array.isArray(data)) {
        for (const row of data) {
          const cached = localOrderStore.get(row.id);
          const norm = normalizeRecord({
            ...cached,
            ...row,
            items: row.order_items?.length ? row.order_items : cached?.items || [],
          });
          byId.set(norm.id, norm);
        }
      }
    } catch (err: any) {
      console.warn('[Delivery] Supabase queue fetch warning:', err.message);
    }

    for (const o of localOrderStore.values()) {
      if (!byId.has(o.id)) byId.set(o.id, o);
    }

    const orders = Array.from(byId.values()).sort(
      (a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime()
    );

    return {
      pending: orders.filter((o) => o.status === 'pending'),
      active: orders.filter((o) => ['accepted', 'packing', 'out_for_delivery'].includes(o.status)),
      completed: orders.filter((o) => ['delivered', 'cancelled'].includes(o.status)).slice(0, 30),
      orders,
    };
  }

  static async transitionStage(params: {
    idOrNumber: string;
    targetStage: OrderStage;
    partnerId?: string;
    partnerName?: string;
    partnerPhone?: string;
    partnerLat?: number;
    partnerLng?: number;
  }): Promise<{ ok: true; order: OrderRecord } | { ok: false; status: number; error: string }> {
    const existing = await this.getOrder(params.idOrNumber);
    if (!existing) {
      return { ok: false, status: 404, error: 'Order not found' };
    }

    const current = normalizeOrderStatus(existing.status);
    const target = normalizeOrderStatus(params.targetStage);

    // Idempotent check if already at exact target stage
    if (current === target) {
      return { ok: true, order: existing };
    }

    const allowedNext = STAGE_TRANSITIONS[current] || [];
    if (!allowedNext.includes(target)) {
      const expected = allowedNext.length ? allowedNext.join(' or ') : 'none (terminal state)';
      return {
        ok: false,
        status: 400,
        error: `Invalid stage transition from '${current}' to '${target}'. Expected next stage: ${expected}.`,
      };
    }

    const now = new Date().toISOString();
    const updates: Record<string, any> = {
      status: target,
      updated_at: now,
    };

    if (target === 'accepted') {
      updates.accepted_at = existing.accepted_at || now;
      updates.delivery_partner_id = params.partnerId || existing.delivery_partner_id || 'partner-live-1';
      updates.delivery_partner_name = params.partnerName || existing.delivery_partner_name || 'Delivery Partner';
      updates.delivery_partner_phone = params.partnerPhone || existing.delivery_partner_phone || '+91 98765 43210';
    } else if (target === 'packing') {
      updates.packed_at = existing.packed_at || now;
      if (params.partnerName) updates.delivery_partner_name = params.partnerName;
      if (params.partnerPhone) updates.delivery_partner_phone = params.partnerPhone;
    } else if (target === 'out_for_delivery') {
      updates.out_for_delivery_at = existing.out_for_delivery_at || now;
      if (typeof params.partnerLat === 'number') updates.partner_lat = params.partnerLat;
      if (typeof params.partnerLng === 'number') updates.partner_lng = params.partnerLng;
      if (params.partnerName) updates.delivery_partner_name = params.partnerName;
    } else if (target === 'delivered') {
      updates.delivered_at = existing.delivered_at || now;
    }

    const updatedOrder: OrderRecord = normalizeRecord({
      ...existing,
      ...updates,
    });

    try {
      const col = isUuid(existing.id) ? 'id' : 'order_number';
      const val = isUuid(existing.id) ? existing.id : existing.order_number;
      const { error } = await supabaseAdmin.from('orders').update(updates).eq(col, val);
      if (error) {
        console.warn('[Delivery] Supabase update note:', error.message);
      }
    } catch (err: any) {
      console.warn('[Delivery] Supabase update exception:', err.message);
    }

    localOrderStore.set(updatedOrder.id, updatedOrder);
    saveLocalOrders(localOrderStore);
    emitOrderUpdate(`stage_${target}`, updatedOrder);

    return { ok: true, order: updatedOrder };
  }

  static async updatePartnerLocation(
    idOrNumber: string,
    lat: number,
    lng: number
  ): Promise<{ ok: true; order: OrderRecord } | { ok: false; status: number; error: string }> {
    const existing = await this.getOrder(idOrNumber);
    if (!existing) {
      return { ok: false, status: 404, error: 'Order not found' };
    }

    const now = new Date().toISOString();
    const updatedOrder: OrderRecord = {
      ...existing,
      partner_lat: lat,
      partner_lng: lng,
      updated_at: now,
    };

    try {
      const col = isUuid(existing.id) ? 'id' : 'order_number';
      await supabaseAdmin
        .from('orders')
        .update({ partner_lat: lat, partner_lng: lng, updated_at: now })
        .eq(col, existing.id);
    } catch {
      // non-fatal cache update
    }

    localOrderStore.set(updatedOrder.id, updatedOrder);
    saveLocalOrders(localOrderStore);
    emitOrderUpdate('location_update', updatedOrder);
    return { ok: true, order: updatedOrder };
  }
}
