'use client';

import { useState, useEffect, useCallback } from 'react';
import { ChevronLeft, MapPin, CreditCard, CheckCircle, Package, Truck, Box, FileText, Download, ArrowRight, Phone, RefreshCw } from 'lucide-react';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip as RechartsTooltip, ResponsiveContainer, LineChart, Line } from 'recharts';
import { useCart, useAuth } from '@/lib/providers';
import { getValidImageUrl } from '@/lib/utils';

// ============================================
// Shared Types & Real-Time Stage Normalization
// ============================================

interface OrderItem {
  id?: string;
  name?: string;
  product_name?: string;
  product_image?: string;
  quantity: number;
  price?: number;
  unit_price?: number;
  total_price?: number;
  image_url?: string;
  category?: string;
}

interface Order {
  id: string;
  order_number: string;
  customer_name: string;
  customer_email: string;
  customer_phone: string;
  delivery_address: string;
  total_amount: number;
  subtotal: number;
  tax: number;
  delivery_fee: number;
  payment_method: string;
  status: string;
  delivery_partner_id?: string | null;
  delivery_partner_name?: string | null;
  delivery_partner_phone?: string | null;
  partner_lat?: number | null;
  partner_lng?: number | null;
  accepted_at?: string | null;
  packed_at?: string | null;
  out_for_delivery_at?: string | null;
  created_at: string;
  delivered_at: string | null;
  items?: OrderItem[];
}

function normalizeStage(status?: string | null): string {
  const s = (status || 'pending').toLowerCase().trim();
  if (s === 'confirmed') return 'accepted';
  if (s === 'processing' || s === 'preparing' || s === 'packed') return 'packing';
  if (s === 'shipped' || s === 'on_the_way' || s === 'en_route') return 'out_for_delivery';
  return s;
}

const API_BASE = (process.env.NEXT_PUBLIC_API_URL || '/api').replace(/\/$/, '');

// ============================================
// 1. CHECKOUT PROTOTYPE (Mobile Redesign)
// ============================================

export function CheckoutPrototype({ onBack, onSuccess }: { onBack: () => void, onSuccess: () => void }) {
  const [isProcessing, setIsProcessing] = useState(false);
  const [selectedAddress, setSelectedAddress] = useState(0);
  const [selectedPayment, setSelectedPayment] = useState(0);
  const { items: cartItems, cartTotal, clearCart } = useCart();
  const { user } = useAuth();

  const deliveryFee = 40;
  const tax = Math.round(cartTotal * 0.05);
  const total = cartTotal + deliveryFee + tax;

  const orderItems: OrderItem[] = cartItems.map(item => ({
    product_name: item.name,
    quantity: item.quantity,
    unit_price: item.price,
    total_price: item.price * item.quantity,
  }));

  const activeAddressStr = (typeof window !== 'undefined' ? localStorage.getItem('grocery_active_address') : null) || 'Chettipedu, Thandalam, Chennai, PIN: 602105';
  const addresses = [
    { label: 'Home', address: activeAddressStr },
  ];
  const paymentMethods = ['UPI / QR', 'Credit / Debit Card', 'Cash on Delivery'];

  const handlePlaceOrder = async () => {
    setIsProcessing(true);
    try {
      const res = await fetch('/api/orders', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          customer_name: user?.email?.split('@')[0] || 'Guest',
          customer_email: user?.email || '',
          user_id: user?.id,
          delivery_address: addresses[selectedAddress]?.address || activeAddressStr,
          payment_method: paymentMethods[selectedPayment],
          items: orderItems,
        }),
      });
      const result = await res.json();
      if (result.success) {
        // Trigger Amazon / Blinkit style Real Device Push Notification
        import('@/lib/push-notifications').then(mod => {
          mod.triggerOrderPlacedPush(result.order?.id || 'GRO-4912', activeAddressStr);
        });
        clearCart();
        onSuccess();
      }
    } catch (e) {
      console.error(e);
    } finally {
      setIsProcessing(false);
    }
  };

  if (cartItems.length === 0) {
    return (
      <div className="flex flex-col min-h-screen bg-neutral-50 px-6 pt-24 items-center">
        <div className="w-40 h-40 bg-neutral-100 rounded-full flex items-center justify-center text-6xl mb-6">🛒</div>
        <h2 className="text-xl font-bold text-neutral-900 mb-2">Cart is empty</h2>
        <p className="text-neutral-400 text-center">Add some items before checking out.</p>
        <button onClick={onBack} className="mt-6 bg-primary text-white px-8 py-3 rounded-2xl font-bold">
          Go Back
        </button>
      </div>
    );
  }

  return (
    <div className="flex flex-col min-h-screen bg-neutral-50 pb-20">
      {/* Header */}
      <div className="bg-white px-6 py-5 flex items-center justify-between sticky top-0 z-10 shadow-sm">
        <button onClick={onBack} className="w-10 h-10 flex items-center justify-center rounded-full bg-neutral-100 hover:bg-neutral-200">
          <ChevronLeft size={20} />
        </button>
        <h1 className="text-lg font-bold text-neutral-900">Checkout</h1>
        <div className="w-10"></div> {/* Spacer */}
      </div>

      <div className="px-6 py-6 space-y-6">
        {/* Delivery Address */}
        <div>
          <h2 className="text-sm font-bold text-neutral-500 uppercase tracking-wider mb-3">Delivery Address</h2>
          <div className="space-y-3">
            {addresses.map((addr, idx) => (
              <div
                key={idx}
                onClick={() => setSelectedAddress(idx)}
                className={`p-4 rounded-3xl cursor-pointer transition flex items-center gap-4 ${selectedAddress === idx ? 'bg-primary-light border border-primary/20' : 'bg-white border border-neutral-100 shadow-sm'}`}
              >
                <div className={`w-12 h-12 rounded-full flex items-center justify-center shrink-0 ${selectedAddress === idx ? 'bg-primary text-white' : 'bg-neutral-100 text-neutral-500'}`}>
                  <MapPin size={20} />
                </div>
                <div className="flex-1">
                  <h3 className={`font-bold text-sm ${selectedAddress === idx ? 'text-primary' : 'text-neutral-900'}`}>{addr.label}</h3>
                  <p className="text-xs text-neutral-500 mt-1 truncate">{addr.address}</p>
                </div>
                {selectedAddress === idx && <CheckCircle size={24} className="text-primary shrink-0" />}
              </div>
            ))}
          </div>
        </div>

        {/* Payment Method */}
        <div>
          <h2 className="text-sm font-bold text-neutral-500 uppercase tracking-wider mb-3">Payment Method</h2>
          <div className="bg-white rounded-3xl p-2 shadow-sm border border-neutral-100">
            {paymentMethods.map((method, idx) => (
              <label
                key={idx}
                onClick={() => setSelectedPayment(idx)}
                className={`flex items-center justify-between p-4 rounded-2xl cursor-pointer transition ${selectedPayment === idx ? 'bg-neutral-50' : ''}`}
              >
                <div className="flex items-center gap-4">
                  <div className={`w-10 h-10 rounded-full flex items-center justify-center ${selectedPayment === idx ? 'bg-primary-light text-primary' : 'bg-neutral-100 text-neutral-500'}`}>
                    <CreditCard size={18} />
                  </div>
                  <span className={`font-bold text-sm ${selectedPayment === idx ? 'text-neutral-900' : 'text-neutral-600'}`}>{method}</span>
                </div>
                <div className={`w-6 h-6 rounded-full border-2 flex items-center justify-center ${selectedPayment === idx ? 'border-primary' : 'border-neutral-300'}`}>
                  {selectedPayment === idx && <div className="w-3 h-3 rounded-full bg-primary" />}
                </div>
              </label>
            ))}
          </div>
        </div>

        {/* Order Items */}
        <div>
          <h2 className="text-sm font-bold text-neutral-500 uppercase tracking-wider mb-3">Items ({cartItems.length})</h2>
          <div className="bg-white p-4 rounded-3xl shadow-sm border border-neutral-100 space-y-3">
            {cartItems.map(item => (
              <div key={item.id} className="flex justify-between items-center">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-xl bg-neutral-50 overflow-hidden shrink-0">
                    {/* eslint-disable-next-line @next/next/no-img-element */}
                    <img
                      src={getValidImageUrl(item.image_url, item.name)}
                      alt={item.name}
                     onError={(e) => { const t = e.target as HTMLImageElement; t.onerror = null; t.src = getValidImageUrl(null, item.name); }}
                      referrerPolicy="no-referrer"
                      className="w-full h-full object-cover"
                    />
                  </div>
                  <div>
                    <p className="text-sm font-bold text-neutral-900 truncate max-w-[150px]">{item.name}</p>
                    <p className="text-xs text-neutral-400">x{item.quantity}</p>
                  </div>
                </div>
                <span className="font-bold text-sm text-neutral-900">₹{item.price * item.quantity}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Order Summary */}
        <div>
          <h2 className="text-sm font-bold text-neutral-500 uppercase tracking-wider mb-3">Order Summary</h2>
          <div className="bg-white p-5 rounded-3xl shadow-sm border border-neutral-100 space-y-3">
            <div className="flex justify-between text-sm"><span className="text-neutral-500">Subtotal</span><span className="font-bold text-neutral-900">₹{cartTotal}</span></div>
            <div className="flex justify-between text-sm"><span className="text-neutral-500">Delivery Fee</span><span className="font-bold text-neutral-900">₹{deliveryFee}</span></div>
            <div className="flex justify-between text-sm"><span className="text-neutral-500">Taxes</span><span className="font-bold text-neutral-900">₹{tax}</span></div>
            <div className="border-t border-neutral-100 pt-3 mt-1 flex justify-between items-center">
              <span className="font-bold text-neutral-900">Total</span>
              <span className="text-2xl font-black text-primary">₹{total}</span>
            </div>
          </div>
        </div>
      </div>

      {/* Checkout Bar fixed at bottom (above nav) */}
      <div className="fixed bottom-[64px] left-0 right-0 max-w-[428px] mx-auto bg-white p-6 rounded-t-3xl shadow-[0_-10px_20px_rgba(0,0,0,0.05)] border-t border-neutral-100">
        <button
          onClick={handlePlaceOrder}
          disabled={isProcessing}
          className="w-full bg-primary text-white py-4 rounded-2xl font-bold text-lg hover:bg-primary-hover shadow-lg shadow-primary/30 disabled:opacity-70 flex justify-center items-center gap-2 transition-transform active:scale-95"
        >
          {isProcessing ? <><span className="animate-spin text-xl">⏳</span> Processing...</> : 'Place Order'}
        </button>
      </div>
    </div>
  );
}


// ============================================
// 2. ORDER HISTORY & REAL-TIME TRACKING
// ============================================

const STAGE_LABELS: Record<string, string> = {
  pending: 'Placed (Awaiting Partner)',
  accepted: 'Partner Accepted',
  packing: 'Packing Items',
  out_for_delivery: 'Out for Delivery',
  delivered: 'Delivered',
  cancelled: 'Cancelled',
};

const STAGE_BADGE_STYLES: Record<string, string> = {
  pending: 'bg-amber-50 text-amber-700 border-amber-200',
  accepted: 'bg-blue-50 text-blue-700 border-blue-200',
  packing: 'bg-indigo-50 text-indigo-700 border-indigo-200',
  out_for_delivery: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  delivered: 'bg-emerald-100 text-emerald-800 border-emerald-300',
  cancelled: 'bg-red-50 text-red-700 border-red-200',
};

export function OrderHistoryPrototype({
  initialOrderId,
  onBack,
  onNavigate,
}: {
  initialOrderId?: string | null;
  onBack?: () => void;
  onNavigate?: (view: string) => void;
}) {
  const [orders, setOrders] = useState<Order[]>([]);
  const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);
  const [loading, setLoading] = useState(true);
  const { session } = useAuth();

  const fetchOrders = useCallback(async () => {
    let localOrders: Order[] = [];
    try {
      const stored = localStorage.getItem('grocery_orders');
      if (stored) localOrders = JSON.parse(stored);
      const lastOrderStr = localStorage.getItem('grocery_last_order');
      if (lastOrderStr && localOrders.length === 0) localOrders = [JSON.parse(lastOrderStr)];
    } catch {}

    let backendOrders: Order[] = [];
    try {
      const headers: Record<string, string> = {};
      if (session?.access_token) {
        headers['Authorization'] = `Bearer ${session.access_token}`;
      }
      const res = await fetch(`${API_BASE}/orders/history`, { headers });
      if (res.ok) {
        const json = await res.json();
        if (json.success && Array.isArray(json.data)) {
          backendOrders = json.data;
        }
      }
      if (backendOrders.length === 0) {
        const res2 = await fetch('/api/orders');
        if (res2.ok) {
          const j2 = await res2.json();
          if (j2.success && Array.isArray(j2.data)) backendOrders = j2.data;
        }
      }
    } catch {}

    const map = new Map<string, Order>();
    backendOrders.forEach((o: any) => {
      map.set(o.id, { ...o, status: normalizeStage(o.status) });
    });
    localOrders.forEach((o: any) => {
      const key = o.id || o.order_number;
      if (!key) return;
      const existing = map.get(key) || Array.from(map.values()).find((b) => b.order_number === key);
      if (!existing) {
        map.set(key, { ...o, status: normalizeStage(o.status) });
      }
    });

    const combined = Array.from(map.values()).sort(
      (a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime()
    );
    setOrders(combined);
    setLoading(false);

    if (initialOrderId) {
      const found = combined.find((o) => o.id === initialOrderId || o.order_number === initialOrderId);
      if (found) setSelectedOrder(found);
    }
  }, [session?.access_token, initialOrderId]);

  useEffect(() => {
    fetchOrders();
    const timer = setInterval(fetchOrders, 6000);
    return () => clearInterval(timer);
  }, [fetchOrders]);

  if (selectedOrder) {
    return (
      <OrderTrackingView
        order={selectedOrder}
        onBack={() => {
          setSelectedOrder(null);
          if (onBack) onBack();
          fetchOrders();
        }}
        onNavigate={onNavigate}
        onOrderUpdated={(updated) => {
          setSelectedOrder(updated);
          setOrders((prev) => prev.map((o) => (o.id === updated.id ? updated : o)));
        }}
      />
    );
  }

  return (
    <div className="flex flex-col min-h-screen bg-slate-50 pb-24">
      <div className="bg-emerald-600 px-6 py-4 flex items-center justify-between sticky top-0 z-10 shadow-sm text-white">
        <div className="flex items-center gap-2">
          <h1 className="text-lg font-black">My Orders</h1>
        </div>
        <div className="flex items-center gap-2">
          <a
            href="/delivery"
            className="text-[11px] font-bold bg-white/15 hover:bg-white/25 px-3 py-1.5 rounded-full flex items-center gap-1 transition-colors"
          >
            <Truck size={13} /> Partner Mode
          </a>
          <button
            onClick={fetchOrders}
            className="p-1.5 rounded-full bg-white/15 hover:bg-white/25 transition-colors"
            title="Refresh Orders"
          >
            <RefreshCw size={15} />
          </button>
        </div>
      </div>

      <div className="p-5 max-w-2xl w-full mx-auto space-y-4">
        {loading ? (
          <div className="space-y-4">
            {[1, 2, 3].map((i) => (
              <div key={i} className="bg-white h-28 rounded-2xl animate-pulse border border-neutral-100" />
            ))}
          </div>
        ) : orders.length === 0 ? (
          <div className="bg-white rounded-3xl p-10 text-center border border-neutral-100 mt-6">
            <div className="text-5xl mb-3">???</div>
            <h2 className="font-black text-neutral-900 text-lg">No orders yet</h2>
            <p className="text-neutral-500 text-sm mt-1">
              Place an order to track real-time partner updates stage by stage.
            </p>
            <button
              onClick={() => onNavigate?.('home')}
              className="mt-5 bg-emerald-600 text-white px-5 py-2.5 rounded-xl font-bold text-sm hover:bg-emerald-700"
            >
              Browse Groceries
            </button>
          </div>
        ) : (
          orders.map((order) => {
            const st = normalizeStage(order.status);
            return (
              <div
                key={order.id}
                onClick={() => setSelectedOrder(order)}
                className="bg-white p-5 rounded-3xl shadow-2xs border border-neutral-100 hover:border-emerald-200 transition-all cursor-pointer active:scale-[0.99]"
              >
                <div className="flex justify-between items-start gap-3 mb-3">
                  <div>
                    <p className="text-xs font-semibold text-neutral-400">
                      Order #{order.order_number || order.id}
                    </p>
                    <p className="font-bold text-neutral-900 mt-0.5">
                      {new Date(order.created_at).toLocaleDateString('en-IN', {
                        day: 'numeric',
                        month: 'short',
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                    </p>
                  </div>
                  <span
                    className={`px-3 py-1 rounded-full text-[11px] font-bold border ${
                      STAGE_BADGE_STYLES[st] || STAGE_BADGE_STYLES.pending
                    }`}
                  >
                    {STAGE_LABELS[st] || st}
                  </span>
                </div>

                {order.delivery_partner_name && (
                  <p className="text-xs text-emerald-700 font-semibold mb-2 flex items-center gap-1.5">
                    <Truck size={13} /> Partner: {order.delivery_partner_name}
                  </p>
                )}

                <div className="flex justify-between items-center pt-3 border-t border-neutral-100">
                  <div>
                    <span className="text-xs text-neutral-400 font-medium">Total Payable</span>
                    <p className="text-base font-black text-emerald-700">
                      ?{Math.round(Number(order.total_amount || 0))}
                    </p>
                  </div>
                  <span className="text-xs font-bold text-emerald-600 flex items-center gap-1">
                    Track Live <ArrowRight size={14} />
                  </span>
                </div>
              </div>
            );
          })
        )}
      </div>
    </div>
  );
}

function OrderTrackingView({
  order: initialOrder,
  onBack,
  onNavigate,
  onOrderUpdated,
}: {
  order: Order;
  onBack: () => void;
  onNavigate?: (view: string) => void;
  onOrderUpdated?: (updated: Order) => void;
}) {
  const { session } = useAuth();
  const [liveOrder, setLiveOrder] = useState<Order>({
    ...initialOrder,
    status: normalizeStage(initialOrder.status),
  });
  const [streamConnected, setStreamConnected] = useState(false);
  const [isCancelling, setIsCancelling] = useState(false);
  const [actionError, setActionError] = useState('');

  const syncOrder = useCallback(async () => {
    try {
      const headers: Record<string, string> = {};
      if (session?.access_token) headers['Authorization'] = `Bearer ${session.access_token}`;
      const res = await fetch(`${API_BASE}/orders/${encodeURIComponent(liveOrder.id)}`, { headers });
      if (res.ok) {
        const json = await res.json();
        if (json.success && json.data) {
          const updated = { ...json.data, status: normalizeStage(json.data.status) };
          setLiveOrder(updated);
          onOrderUpdated?.(updated);
          return;
        }
      }
      const res2 = await fetch(`/api/orders?id=${encodeURIComponent(liveOrder.id)}`);
      if (res2.ok) {
        const j2 = await res2.json();
        if (j2.success && j2.data) {
          const updated = { ...j2.data, status: normalizeStage(j2.data.status) };
          setLiveOrder(updated);
          onOrderUpdated?.(updated);
        }
      }
    } catch {}
  }, [liveOrder.id, session?.access_token, onOrderUpdated]);

  useEffect(() => {
    syncOrder();
    const poll = setInterval(syncOrder, 3500);

    let es: EventSource | null = null;
    if (session?.access_token && typeof EventSource !== 'undefined') {
      try {
        es = new EventSource(
          `${API_BASE}/orders/${encodeURIComponent(liveOrder.id)}/stream?token=${encodeURIComponent(
            session.access_token
          )}`
        );
        es.onopen = () => setStreamConnected(true);
        es.onmessage = (evt) => {
          try {
            const payload = JSON.parse(evt.data);
            if (payload.order) {
              const updated = { ...payload.order, status: normalizeStage(payload.order.status) };
              setLiveOrder(updated);
              onOrderUpdated?.(updated);
            }
          } catch {}
        };
        es.onerror = () => setStreamConnected(false);
      } catch {
        setStreamConnected(false);
      }
    }

    return () => {
      clearInterval(poll);
      es?.close();
    };
  }, [liveOrder.id, session?.access_token, syncOrder, onOrderUpdated]);

  const handleCancelOrder = async () => {
    setIsCancelling(true);
    setActionError('');
    try {
      const headers: Record<string, string> = { 'Content-Type': 'application/json' };
      if (session?.access_token) headers['Authorization'] = `Bearer ${session.access_token}`;
      const res = await fetch(`${API_BASE}/orders/${encodeURIComponent(liveOrder.id)}/cancel`, {
        method: 'POST',
        headers,
      });
      const data = await res.json().catch(() => ({}));
      if (res.ok && data.success && data.data) {
        const updated = { ...data.data, status: normalizeStage(data.data.status) };
        setLiveOrder(updated);
        onOrderUpdated?.(updated);
      } else {
        setActionError(data.error || 'Cannot cancel order in current stage');
      }
    } catch {
      setActionError('Network error while cancelling order');
    } finally {
      setIsCancelling(false);
    }
  };

  const currentStage = normalizeStage(liveOrder.status);
  const steps = ['pending', 'accepted', 'packing', 'out_for_delivery', 'delivered'];
  const currentStepIdx = steps.indexOf(currentStage);

  const stageRows = [
    {
      key: 'pending',
      title: 'Order Placed',
      desc: 'Waiting for delivery partner confirmation',
      time: liveOrder.created_at,
    },
    {
      key: 'accepted',
      title: 'Accepted by Partner',
      desc: liveOrder.delivery_partner_name
        ? `${liveOrder.delivery_partner_name} accepted your order`
        : 'Delivery partner assigned to your order',
      time: liveOrder.accepted_at,
    },
    {
      key: 'packing',
      title: 'Packing Items',
      desc: 'Store & partner verifying and packing groceries',
      time: liveOrder.packed_at,
    },
    {
      key: 'out_for_delivery',
      title: 'Out for Delivery',
      desc: 'Delivery partner is on the way to your address',
      time: liveOrder.out_for_delivery_at,
    },
    {
      key: 'delivered',
      title: 'Delivered',
      desc: 'Order handed over safely at your doorstep',
      time: liveOrder.delivered_at,
    },
  ];

  return (
    <div className="flex flex-col min-h-screen bg-slate-50 pb-28">
      <div className="bg-white px-5 py-4 flex items-center justify-between border-b border-neutral-100 sticky top-0 z-10 shadow-2xs">
        <div className="flex items-center">
          <button onClick={onBack} className="p-2 hover:bg-neutral-100 rounded-full mr-2">
            <ChevronLeft size={22} className="text-neutral-700" />
          </button>
          <div>
            <h1 className="text-base font-black text-neutral-900">
              Order #{liveOrder.order_number || liveOrder.id}
            </h1>
            <p className="text-[11px] font-semibold text-emerald-600 flex items-center gap-1.5">
              <span
                className={`inline-block w-2 h-2 rounded-full ${
                  streamConnected ? 'bg-emerald-500 animate-pulse' : 'bg-amber-500'
                }`}
              />
              {streamConnected ? 'Real-Time Live Stream Active' : 'Live Syncing'}
            </p>
          </div>
        </div>
        <a
          href="/delivery"
          className="text-[11px] font-bold bg-emerald-50 text-emerald-700 border border-emerald-200 px-3 py-1.5 rounded-xl hover:bg-emerald-100"
        >
          Partner Portal
        </a>
      </div>

      <div className="p-5 max-w-2xl w-full mx-auto space-y-5">
        {/* Status Summary Banner */}
        <div
          className={`rounded-3xl p-5 border shadow-2xs ${
            currentStage === 'cancelled'
              ? 'bg-red-50 border-red-200 text-red-900'
              : 'bg-white border-emerald-200/70 text-neutral-900'
          }`}
        >
          <span className="inline-block text-[10px] font-black uppercase tracking-widest bg-emerald-50 text-emerald-700 border border-emerald-200 px-2.5 py-1 rounded-full">
            Live Order Stage
          </span>
          <h2 className="text-xl font-black mt-2">
            {STAGE_LABELS[currentStage] || currentStage}
          </h2>
          <p className="text-xs text-neutral-500 mt-1">
            Updates automatically as your delivery partner progresses each stage.
          </p>
        </div>

        {/* Real Assigned Partner Card */}
        <div className="bg-white rounded-3xl p-5 border border-neutral-100 shadow-2xs flex items-center justify-between gap-4">
          <div className="flex items-center gap-3.5">
            <div className="w-12 h-12 rounded-2xl bg-emerald-50 border border-emerald-100 flex items-center justify-center text-emerald-600">
              <Truck size={22} />
            </div>
            <div>
              <p className="text-[11px] font-bold uppercase tracking-wider text-neutral-400">
                Delivery Partner
              </p>
              <p className="font-bold text-neutral-900 text-sm">
                {liveOrder.delivery_partner_name || 'Awaiting Partner Acceptance'}
              </p>
              <p className="text-xs text-neutral-500 mt-0.5">
                {liveOrder.delivery_partner_phone || 'Will appear once accepted'}
              </p>
              {liveOrder.partner_lat && liveOrder.partner_lng && (
                <p className="text-[11px] text-emerald-600 font-semibold mt-0.5">
                  Live GPS: {Number(liveOrder.partner_lat).toFixed(4)}, {Number(liveOrder.partner_lng).toFixed(4)}
                </p>
              )}
            </div>
          </div>
          {liveOrder.delivery_partner_phone && (
            <a
              href={`tel:${liveOrder.delivery_partner_phone}`}
              className="p-3 rounded-2xl bg-emerald-50 text-emerald-700 hover:bg-emerald-100"
            >
              <Phone size={18} />
            </a>
          )}
        </div>

        {/* 5-Stage Real-Time Stepper */}
        {currentStage !== 'cancelled' && (
          <div className="bg-white p-5 rounded-3xl border border-neutral-100 shadow-2xs">
            <h3 className="text-xs font-bold text-neutral-400 uppercase tracking-wider mb-5">
              Stage-by-Stage Progress
            </h3>
            <div className="relative pl-6 space-y-6">
              <div className="absolute left-[11px] top-2 bottom-2 w-0.5 bg-neutral-100" />
              {stageRows.map((step, idx) => {
                const done = idx <= currentStepIdx;
                const active = idx === currentStepIdx;
                return (
                  <div key={step.key} className="relative">
                    <div
                      className={`absolute -left-6 top-0.5 w-6 h-6 rounded-full flex items-center justify-center border-2 transition-colors ${
                        active
                          ? 'bg-emerald-600 border-emerald-200 text-white shadow-sm'
                          : done
                          ? 'bg-emerald-600 border-emerald-600 text-white'
                          : 'bg-white border-neutral-200 text-neutral-300'
                      }`}
                    >
                      <CheckCircle size={13} />
                    </div>
                    <div className="flex items-start justify-between gap-2">
                      <div>
                        <p
                          className={`text-sm font-bold ${
                            done ? 'text-neutral-900' : 'text-neutral-400'
                          }`}
                        >
                          {step.title}
                        </p>
                        <p className="text-xs text-neutral-500 mt-0.5">{step.desc}</p>
                      </div>
                      {step.time && (
                        <span className="text-[10px] font-semibold text-neutral-400 shrink-0">
                          {new Date(step.time).toLocaleTimeString('en-IN', {
                            hour: '2-digit',
                            minute: '2-digit',
                          })}
                        </span>
                      )}
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* Delivery Address & Items */}
        <div className="bg-white p-5 rounded-3xl border border-neutral-100 shadow-2xs space-y-4">
          <div className="flex items-start gap-3">
            <MapPin size={18} className="text-emerald-600 shrink-0 mt-0.5" />
            <div>
              <p className="text-xs font-bold text-neutral-400 uppercase tracking-wider">
                Delivery Address
              </p>
              <p className="text-sm font-semibold text-neutral-800 mt-0.5">
                {liveOrder.delivery_address}
              </p>
            </div>
          </div>

          {Array.isArray(liveOrder.items) && liveOrder.items.length > 0 && (
            <div className="pt-3 border-t border-neutral-100 space-y-2">
              <p className="text-xs font-bold text-neutral-400 uppercase tracking-wider">
                Items ({liveOrder.items.length})
              </p>
              {liveOrder.items.map((it, idx) => (
                <div key={idx} className="flex items-center justify-between text-sm">
                  <div className="flex items-center gap-2.5 min-w-0">
                    <img
                      src={getValidImageUrl(it.image_url || it.product_image, it.name || it.product_name || '')}
                      alt={it.name || it.product_name || ''}
                      className="w-9 h-9 rounded-lg object-contain bg-neutral-50 border border-neutral-100 shrink-0"
                    />
                    <span className="truncate font-medium text-neutral-800">
                      {it.name || it.product_name} ? {it.quantity}
                    </span>
                  </div>
                  <span className="font-bold text-neutral-900 shrink-0">
                    ?{Math.round(Number(it.total_price ?? Number(it.unit_price ?? it.price ?? 0) * it.quantity))}
                  </span>
                </div>
              ))}
            </div>
          )}

          <div className="pt-3 border-t border-neutral-100 flex items-center justify-between">
            <span className="text-sm font-bold text-neutral-600">Total ({liveOrder.payment_method})</span>
            <span className="text-lg font-black text-emerald-700">
              ?{Math.round(Number(liveOrder.total_amount || 0))}
            </span>
          </div>
        </div>

        {actionError && (
          <div className="bg-red-50 border border-red-200 text-red-700 text-xs font-semibold px-4 py-3 rounded-xl">
            {actionError}
          </div>
        )}

        {(currentStage === 'pending' || currentStage === 'accepted') && (
          <button
            disabled={isCancelling}
            onClick={handleCancelOrder}
            className="w-full py-3.5 rounded-2xl border border-red-200 bg-red-50 text-red-600 font-bold text-sm hover:bg-red-100 transition-colors"
          >
            {isCancelling ? 'Cancelling...' : 'Cancel Order'}
          </button>
        )}
      </div>
    </div>
  );
}

// ============================================
// 3. ANALYTICS DASHBOARD (Dark Mode Mockup match)
// ============================================

export function OrderAnalyticsPrototype() {
  const [data, setData] = useState<any>(null);

  useEffect(() => {
    fetch('/api/analytics')
      .then(async res => {
        if (!res.ok) return null;
        const ct = res.headers.get('content-type');
        if (!ct || !ct.includes('application/json')) return null;
        return res.json();
      })
      .then(r => { if (r && r.data) setData(r.data); });
  }, []);

  if (!data) return <div className="bg-[#111315] min-h-screen"></div>;

  return (
    <div className="min-h-screen bg-[#111315] text-white p-6 pb-24 font-sans">
      <div className="flex justify-between items-center mb-8 pt-4">
        <div>
          <h1 className="text-2xl font-black tracking-tight">Dashboard</h1>
          <p className="text-[#8e939a] text-sm mt-1">Store Overview</p>
        </div>
        <div className="w-10 h-10 rounded-full bg-[#1e2024] flex items-center justify-center border border-[#2b2d31]">
          <span className="text-lg">📊</span>
        </div>
      </div>

      <div className="grid grid-cols-2 gap-4 mb-6">
        <div className="bg-[#1e2024] p-5 rounded-3xl border border-[#2b2d31]">
          <div className="w-10 h-10 rounded-full bg-primary/20 text-primary flex items-center justify-center mb-4"><span className="text-lg">💵</span></div>
          <p className="text-[#8e939a] text-xs font-bold uppercase tracking-wider mb-1">Revenue</p>
          <h2 className="text-xl font-black">₹{(data.totalRevenue / 1000).toFixed(1)}k</h2>
        </div>
        <div className="bg-[#1e2024] p-5 rounded-3xl border border-[#2b2d31]">
          <div className="w-10 h-10 rounded-full bg-blue-500/20 text-blue-500 flex items-center justify-center mb-4"><span className="text-lg">📦</span></div>
          <p className="text-[#8e939a] text-xs font-bold uppercase tracking-wider mb-1">Orders</p>
          <h2 className="text-xl font-black">{data.totalOrders}</h2>
        </div>
      </div>

      <div className="bg-[#1e2024] p-6 rounded-3xl border border-[#2b2d31] mb-6">
        <div className="flex justify-between items-center mb-6">
          <h3 className="font-bold text-sm text-white">Revenue Trend</h3>
          <span className="text-xs text-primary bg-primary/20 px-2 py-1 rounded-md font-bold">+14%</span>
        </div>
        <div className="h-48 w-full -ml-4">
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={data.chartData}>
              <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#2b2d31" />
              <XAxis dataKey="name" axisLine={false} tickLine={false} tick={{ fill: '#8e939a', fontSize: 10 }} />
              <YAxis axisLine={false} tickLine={false} tick={{ fill: '#8e939a', fontSize: 10 }} />
              <RechartsTooltip contentStyle={{ backgroundColor: '#111315', border: '1px solid #2b2d31', borderRadius: '12px', color: '#fff' }} />
              <Line type="monotone" dataKey="revenue" stroke="#22c55e" strokeWidth={3} dot={false} activeDot={{ r: 6, fill: '#22c55e', stroke: '#111315', strokeWidth: 2 }} />
            </LineChart>
          </ResponsiveContainer>
        </div>
      </div>

      <div className="bg-[#1e2024] p-6 rounded-3xl border border-[#2b2d31]">
        <h3 className="font-bold text-sm text-white mb-6">Order Volume</h3>
        <div className="h-40 w-full -ml-4">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={data.chartData}>
              <XAxis dataKey="name" axisLine={false} tickLine={false} tick={{ fill: '#8e939a', fontSize: 10 }} />
              <RechartsTooltip cursor={{ fill: '#2b2d31' }} contentStyle={{ backgroundColor: '#111315', border: 'none', borderRadius: '12px' }} />
              <Bar dataKey="orders" fill="#22c55e" radius={[4, 4, 0, 0]} barSize={20} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>
    </div>
  );
}
