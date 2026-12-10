'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Truck,
  Package,
  CheckCircle2,
  MapPin,
  Phone,
  Clock,
  RefreshCw,
  ArrowLeft,
  Navigation,
  Box,
  UserCheck,
} from 'lucide-react';
import { useAuth } from '@/lib/providers';
import { AuthFlow } from '../auth-flow';

const API_BASE = (process.env.NEXT_PUBLIC_API_URL || '/api').replace(/\/$/, '');

const STAGE_META: Record<
  string,
  { label: string; color: string; nextLabel?: string; nextEndpoint?: string }
> = {
  pending: {
    label: 'New Request (Pending)',
    color: 'bg-amber-50 text-amber-700 border-amber-200',
    nextLabel: 'Accept Order',
    nextEndpoint: 'accept',
  },
  accepted: {
    label: 'Accepted by Partner',
    color: 'bg-blue-50 text-blue-700 border-blue-200',
    nextLabel: 'Mark Packing',
    nextEndpoint: 'pack',
  },
  packing: {
    label: 'Packing Items',
    color: 'bg-indigo-50 text-indigo-700 border-indigo-200',
    nextLabel: 'Out for Delivery',
    nextEndpoint: 'out-for-delivery',
  },
  out_for_delivery: {
    label: 'Out for Delivery',
    color: 'bg-emerald-50 text-emerald-700 border-emerald-200',
    nextLabel: 'Mark Delivered',
    nextEndpoint: 'deliver',
  },
  delivered: {
    label: 'Delivered',
    color: 'bg-emerald-100 text-emerald-800 border-emerald-300',
  },
  cancelled: {
    label: 'Cancelled',
    color: 'bg-red-50 text-red-700 border-red-200',
  },
};

export default function DeliveryPartnerPortal() {
  const { user, session, loading } = useAuth();
  const [orders, setOrders] = useState<any[]>([]);
  const [fetching, setFetching] = useState(true);
  const [busyOrderId, setBusyOrderId] = useState<string | null>(null);
  const [tab, setTab] = useState<'pending' | 'active' | 'completed'>('pending');
  const [partnerName, setPartnerName] = useState('Live Partner');
  const [partnerPhone, setPartnerPhone] = useState('+91 98765 43210');
  const [toast, setToast] = useState<{ type: 'ok' | 'err'; text: string } | null>(null);
  const [streamStatus, setStreamStatus] = useState<'live' | 'polling'>('polling');

  useEffect(() => {
    if (user) {
      setPartnerName(
        localStorage.getItem('delivery_partner_name') ||
          user.user_metadata?.full_name ||
          user.email?.split('@')[0] ||
          'Delivery Partner'
      );
      setPartnerPhone(localStorage.getItem('delivery_partner_phone') || '+91 98765 43210');
    }
  }, [user]);

  const authHeaders = useMemo(() => {
    const h: Record<string, string> = { 'Content-Type': 'application/json' };
    if (session?.access_token) h['Authorization'] = `Bearer ${session.access_token}`;
    return h;
  }, [session?.access_token]);

  const loadQueue = useCallback(async () => {
    try {
      if (session?.access_token) {
        const res = await fetch(`${API_BASE}/delivery/orders`, { headers: authHeaders });
        if (res.ok) {
          const data = await res.json();
          if (data.success && Array.isArray(data.orders)) {
            setOrders(data.orders);
            setFetching(false);
            return;
          }
        }
      }
      const resFallback = await fetch('/api/orders');
      if (resFallback.ok) {
        const d = await resFallback.json();
        if (d.success && Array.isArray(d.data)) {
          setOrders(d.data);
        }
      }
    } catch {
      // handled gracefully via retry polling
    } finally {
      setFetching(false);
    }
  }, [authHeaders, session?.access_token]);

  useEffect(() => {
    if (!user) return;
    loadQueue();
    const poll = setInterval(loadQueue, 4000);

    let es: EventSource | null = null;
    if (session?.access_token && typeof EventSource !== 'undefined') {
      try {
        es = new EventSource(
          `${API_BASE}/delivery/stream?token=${encodeURIComponent(session.access_token)}`
        );
        es.onopen = () => setStreamStatus('live');
        es.onmessage = (evt) => {
          try {
            const payload = JSON.parse(evt.data);
            if (payload.type === 'snapshot' && Array.isArray(payload.orders)) {
              setOrders(payload.orders);
              setFetching(false);
            } else if (payload.order?.id) {
              setOrders((prev) => {
                const idx = prev.findIndex((o) => o.id === payload.order.id);
                if (idx >= 0) {
                  const next = [...prev];
                  next[idx] = payload.order;
                  return next;
                }
                return [payload.order, ...prev];
              });
            }
          } catch {
            // ignore malformed heartbeat
          }
        };
        es.onerror = () => setStreamStatus('polling');
      } catch {
        setStreamStatus('polling');
      }
    }

    return () => {
      clearInterval(poll);
      es?.close();
    };
  }, [user, session?.access_token, loadQueue]);

  const advanceStage = async (order: any, endpoint: string) => {
    setBusyOrderId(order.id);
    setToast(null);
    localStorage.setItem('delivery_partner_name', partnerName);
    localStorage.setItem('delivery_partner_phone', partnerPhone);

    try {
      const bodyPayload = {
        partner_id: user?.id || 'partner-live-1',
        partner_name: partnerName,
        partner_phone: partnerPhone,
        lat: 12.9716 + (Math.random() - 0.5) * 0.01,
        lng: 77.5946 + (Math.random() - 0.5) * 0.01,
      };

      const res = await fetch(`${API_BASE}/delivery/orders/${order.id}/${endpoint}`, {
        method: 'POST',
        headers: authHeaders,
        body: JSON.stringify(bodyPayload),
      });
      const json = await res.json().catch(() => ({}));
      if (!res.ok || !json.success) {
        throw new Error(json.error || `Failed stage update (${res.status})`);
      }

      const updated = json.order || json.data;
      if (updated) {
        setOrders((prev) => prev.map((o) => (o.id === order.id ? updated : o)));
      }
      setToast({ type: 'ok', text: `Order #${order.order_number || order.id} updated to ${updated?.status}` });
    } catch (err: any) {
      setToast({ type: 'err', text: err.message || 'Could not update order stage' });
    } finally {
      setBusyOrderId(null);
    }
  };

  const pingLiveGps = async (order: any) => {
    setBusyOrderId(order.id);
    try {
      const lat = 12.9716 + (Math.random() - 0.5) * 0.015;
      const lng = 77.5946 + (Math.random() - 0.5) * 0.015;
      const res = await fetch(`${API_BASE}/delivery/orders/${order.id}/location`, {
        method: 'PATCH',
        headers: authHeaders,
        body: JSON.stringify({ lat, lng }),
      });
      const json = await res.json().catch(() => ({}));
      if (res.ok && json.success && json.order) {
        setOrders((prev) => prev.map((o) => (o.id === order.id ? json.order : o)));
        setToast({ type: 'ok', text: `Live GPS updated (${lat.toFixed(4)}, ${lng.toFixed(4)})` });
      }
    } catch {
      setToast({ type: 'err', text: 'Location ping failed' });
    } finally {
      setBusyOrderId(null);
    }
  };

  if (loading) {
    return <div className="min-h-screen bg-slate-50 flex items-center justify-center text-2xl">🚚</div>;
  }

  if (!user) {
    return <AuthFlow onComplete={() => loadQueue()} />;
  }

  const pendingOrders = orders.filter((o) => o.status === 'pending');
  const activeOrders = orders.filter((o) =>
    ['accepted', 'packing', 'out_for_delivery'].includes(o.status)
  );
  const completedOrders = orders.filter((o) => ['delivered', 'cancelled'].includes(o.status));

  const visibleOrders =
    tab === 'pending' ? pendingOrders : tab === 'active' ? activeOrders : completedOrders;

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900 pb-16">
      {/* Header */}
      <header className="bg-emerald-600 text-white px-5 py-4 sticky top-0 z-20 shadow-sm">
        <div className="max-w-3xl mx-auto flex items-center justify-between gap-3">
          <div className="flex items-center gap-3">
            <a
              href="/"
              className="p-2 rounded-xl bg-white/15 hover:bg-white/25 transition-colors"
              title="Back to Storefront"
            >
              <ArrowLeft size={18} />
            </a>
            <div>
              <h1 className="text-lg font-black flex items-center gap-2">
                <Truck size={20} /> Delivery Partner Portal
              </h1>
              <p className="text-xs text-emerald-100 flex items-center gap-1.5">
                <span
                  className={`inline-block w-2 h-2 rounded-full ${
                    streamStatus === 'live' ? 'bg-lime-300 animate-pulse' : 'bg-amber-300'
                  }`}
                />
                {streamStatus === 'live' ? 'Real-Time SSE Connected' : 'Live Sync Active'}
              </p>
            </div>
          </div>
          <button
            onClick={loadQueue}
            className="p-2 rounded-xl bg-white/15 hover:bg-white/25 transition-colors"
            title="Refresh Queue"
          >
            <RefreshCw size={18} />
          </button>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 pt-5 space-y-4">
        {/* Partner Details Card */}
        <div className="bg-white rounded-2xl p-4 border border-slate-200 shadow-2xs grid sm:grid-cols-2 gap-3">
          <div>
            <label className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
              Partner Name
            </label>
            <input
              value={partnerName}
              onChange={(e) => setPartnerName(e.target.value)}
              className="mt-1 w-full px-3 py-2 text-sm font-semibold rounded-xl border border-slate-200 focus:border-emerald-500 outline-none"
              placeholder="Partner full name"
            />
          </div>
          <div>
            <label className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
              Partner Phone
            </label>
            <input
              value={partnerPhone}
              onChange={(e) => setPartnerPhone(e.target.value)}
              className="mt-1 w-full px-3 py-2 text-sm font-semibold rounded-xl border border-slate-200 focus:border-emerald-500 outline-none"
              placeholder="+91 98765 43210"
            />
          </div>
        </div>

        {toast && (
          <div
            className={`px-4 py-3 rounded-xl text-sm font-semibold border ${
              toast.type === 'ok'
                ? 'bg-emerald-50 text-emerald-700 border-emerald-200'
                : 'bg-red-50 text-red-700 border-red-200'
            }`}
          >
            {toast.text}
          </div>
        )}

        {/* Stage Queue Tabs */}
        <div className="flex gap-2 bg-white p-1.5 rounded-2xl border border-slate-200">
          <button
            onClick={() => setTab('pending')}
            className={`flex-1 py-2.5 px-3 rounded-xl text-xs font-bold transition-colors ${
              tab === 'pending'
                ? 'bg-emerald-600 text-white'
                : 'text-slate-600 hover:bg-slate-50'
            }`}
          >
            New Requests ({pendingOrders.length})
          </button>
          <button
            onClick={() => setTab('active')}
            className={`flex-1 py-2.5 px-3 rounded-xl text-xs font-bold transition-colors ${
              tab === 'active'
                ? 'bg-emerald-600 text-white'
                : 'text-slate-600 hover:bg-slate-50'
            }`}
          >
            In Progress ({activeOrders.length})
          </button>
          <button
            onClick={() => setTab('completed')}
            className={`flex-1 py-2.5 px-3 rounded-xl text-xs font-bold transition-colors ${
              tab === 'completed'
                ? 'bg-emerald-600 text-white'
                : 'text-slate-600 hover:bg-slate-50'
            }`}
          >
            Completed ({completedOrders.length})
          </button>
        </div>

        {/* Orders List */}
        {fetching ? (
          <div className="bg-white rounded-2xl p-10 text-center text-slate-400 border border-slate-200">
            Loading live delivery queue...
          </div>
        ) : visibleOrders.length === 0 ? (
          <div className="bg-white rounded-2xl p-10 text-center border border-slate-200">
            <Package size={36} className="mx-auto text-slate-300 mb-3" />
            <p className="font-bold text-slate-700">No orders in this stage</p>
            <p className="text-xs text-slate-400 mt-1">
              New customer orders appear here in real time.
            </p>
          </div>
        ) : (
          <div className="space-y-3">
            {visibleOrders.map((order) => {
              const meta = STAGE_META[order.status] || STAGE_META.pending;
              const isBusy = busyOrderId === order.id;

              return (
                <div
                  key={order.id}
                  className="bg-white rounded-2xl p-4 border border-slate-200 shadow-2xs space-y-3"
                >
                  <div className="flex flex-wrap items-start justify-between gap-2">
                    <div>
                      <p className="font-black text-slate-900 text-sm">
                        #{order.order_number || order.id}
                      </p>
                      <p className="text-xs text-slate-500 flex items-center gap-1 mt-0.5">
                        <Clock size={12} />{' '}
                        {new Date(order.created_at).toLocaleString()}
                      </p>
                    </div>
                    <span
                      className={`text-[11px] font-bold px-2.5 py-1 rounded-full border ${meta.color}`}
                    >
                      {meta.label}
                    </span>
                  </div>

                  <div className="bg-slate-50 rounded-xl p-3 space-y-1.5 text-xs">
                    <p className="font-bold text-slate-800">
                      Customer: {order.customer_name} • ₹{Math.round(Number(order.total_amount || 0))} ({order.payment_method})
                    </p>
                    <p className="text-slate-600 flex items-start gap-1.5">
                      <MapPin size={14} className="text-emerald-600 shrink-0 mt-0.5" />
                      <span>{order.delivery_address}</span>
                    </p>
                    {order.delivery_partner_name && (
                      <p className="text-emerald-700 font-semibold flex items-center gap-1.5">
                        <UserCheck size={14} /> Assigned: {order.delivery_partner_name} (
                        {order.delivery_partner_phone || '+91 98765 43210'})
                      </p>
                    )}
                    {order.partner_lat && order.partner_lng && (
                      <p className="text-slate-500 flex items-center gap-1.5">
                        <Navigation size={13} className="text-emerald-600" /> GPS:{' '}
                        {Number(order.partner_lat).toFixed(4)}, {Number(order.partner_lng).toFixed(4)}
                      </p>
                    )}
                  </div>

                  {Array.isArray(order.items) && order.items.length > 0 && (
                    <div className="text-xs text-slate-600 flex flex-wrap gap-1.5">
                      {order.items.map((it: any, idx: number) => (
                        <span
                          key={idx}
                          className="bg-slate-100 px-2 py-1 rounded-lg font-medium inline-flex items-center gap-1"
                        >
                          <Box size={11} /> {it.product_name} × {it.quantity}
                        </span>
                      ))}
                    </div>
                  )}

                  {/* Stage Timeline Chips */}
                  <div className="flex flex-wrap gap-1.5 text-[10px] font-semibold text-slate-500">
                    <span className="px-2 py-0.5 rounded bg-emerald-50 text-emerald-700">
                      ✓ Placed
                    </span>
                    <span
                      className={`px-2 py-0.5 rounded ${
                        order.accepted_at || ['accepted', 'packing', 'out_for_delivery', 'delivered'].includes(order.status)
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-slate-100 text-slate-400'
                      }`}
                    >
                      {order.accepted_at ? '✓ Accepted' : 'Accepted'}
                    </span>
                    <span
                      className={`px-2 py-0.5 rounded ${
                        order.packed_at || ['packing', 'out_for_delivery', 'delivered'].includes(order.status)
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-slate-100 text-slate-400'
                      }`}
                    >
                      {order.packed_at ? '✓ Packing' : 'Packing'}
                    </span>
                    <span
                      className={`px-2 py-0.5 rounded ${
                        order.out_for_delivery_at || ['out_for_delivery', 'delivered'].includes(order.status)
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-slate-100 text-slate-400'
                      }`}
                    >
                      {order.out_for_delivery_at ? '✓ Out for Delivery' : 'Out for Delivery'}
                    </span>
                    <span
                      className={`px-2 py-0.5 rounded ${
                        order.status === 'delivered'
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-slate-100 text-slate-400'
                      }`}
                    >
                      {order.status === 'delivered' ? '✓ Delivered' : 'Delivered'}
                    </span>
                  </div>

                  {/* Stage Transition Actions */}
                  {meta.nextEndpoint && (
                    <div className="flex gap-2 pt-1">
                      <button
                        disabled={isBusy}
                        onClick={() => advanceStage(order, meta.nextEndpoint!)}
                        className="flex-1 bg-emerald-600 hover:bg-emerald-700 disabled:opacity-60 text-white py-2.5 px-4 rounded-xl text-xs font-bold flex items-center justify-center gap-1.5 transition-colors cursor-pointer"
                      >
                        <CheckCircle2 size={15} />
                        {isBusy ? 'Updating...' : meta.nextLabel}
                      </button>

                      {order.status === 'out_for_delivery' && (
                        <button
                          disabled={isBusy}
                          onClick={() => pingLiveGps(order)}
                          className="bg-slate-100 hover:bg-slate-200 text-slate-700 py-2.5 px-3 rounded-xl text-xs font-bold flex items-center gap-1 cursor-pointer"
                          title="Update Partner Live GPS"
                        >
                          <Navigation size={14} /> Ping GPS
                        </button>
                      )}
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </main>
    </div>
  );
}
