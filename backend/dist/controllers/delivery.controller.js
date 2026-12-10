"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.DeliveryController = void 0;
const order_events_service_1 = require("../services/order-events.service");
function extractPartnerDetails(req) {
    const user = req.user || {};
    const partnerName = req.body?.partner_name ||
        req.body?.delivery_partner_name ||
        user?.user_metadata?.full_name ||
        (user?.email ? String(user.email).split('@')[0] : 'Delivery Partner');
    const partnerPhone = req.body?.partner_phone ||
        req.body?.delivery_partner_phone ||
        user?.phone ||
        '+91 98765 43210';
    const partnerId = req.body?.partner_id || user?.id || 'partner-live-1';
    const partnerLat = req.body?.lat !== undefined ? Number(req.body.lat)
        : req.body?.partner_lat !== undefined ? Number(req.body.partner_lat) : undefined;
    const partnerLng = req.body?.lng !== undefined ? Number(req.body.lng)
        : req.body?.partner_lng !== undefined ? Number(req.body.partner_lng) : undefined;
    return { partnerId, partnerName, partnerPhone, partnerLat, partnerLng };
}
async function handleStageTransition(req, res, stage) {
    try {
        const id = String(req.params.id || '');
        const partner = extractPartnerDetails(req);
        const result = await order_events_service_1.OrderWorkflowService.transitionStage({
            idOrNumber: id,
            targetStage: stage,
            ...partner,
        });
        if (!result.ok) {
            return res.status(result.status).json({ success: false, error: result.error });
        }
        return res.status(200).json({
            success: true,
            order: result.order,
            data: result.order,
        });
    }
    catch (error) {
        return res.status(500).json({ success: false, error: error.message || 'Stage update failed' });
    }
}
class DeliveryController {
    // GET /api/delivery/orders
    static async listQueue(req, res) {
        try {
            const queue = await order_events_service_1.OrderWorkflowService.getDeliveryQueue();
            return res.status(200).json({ success: true, ...queue });
        }
        catch (error) {
            return res.status(500).json({ success: false, error: error.message });
        }
    }
    // GET /api/delivery/stream (SSE live order feed for Delivery Partners)
    static async streamQueue(req, res) {
        res.writeHead(200, {
            'Content-Type': 'text/event-stream',
            'Cache-Control': 'no-cache, no-transform',
            Connection: 'keep-alive',
            'X-Accel-Buffering': 'no',
        });
        res.flushHeaders?.();
        const queue = await order_events_service_1.OrderWorkflowService.getDeliveryQueue();
        res.write(`data: ${JSON.stringify({ type: 'snapshot', ...queue })}\n\n`);
        const listener = (payload) => {
            res.write(`data: ${JSON.stringify(payload)}\n\n`);
        };
        order_events_service_1.orderEventsBus.on('delivery:all', listener);
        const heartbeat = setInterval(() => {
            res.write(`: heartbeat ${Date.now()}\n\n`);
        }, 20000);
        req.on('close', () => {
            clearInterval(heartbeat);
            order_events_service_1.orderEventsBus.off('delivery:all', listener);
        });
    }
    // POST /api/delivery/orders/:id/accept (pending -> accepted)
    static acceptOrder(req, res) {
        return handleStageTransition(req, res, 'accepted');
    }
    // POST /api/delivery/orders/:id/pack (accepted -> packing)
    static packOrder(req, res) {
        return handleStageTransition(req, res, 'packing');
    }
    // POST /api/delivery/orders/:id/out-for-delivery (packing -> out_for_delivery)
    static outForDelivery(req, res) {
        return handleStageTransition(req, res, 'out_for_delivery');
    }
    // POST /api/delivery/orders/:id/deliver (out_for_delivery -> delivered)
    static deliverOrder(req, res) {
        return handleStageTransition(req, res, 'delivered');
    }
    // PATCH /api/delivery/orders/:id/stage
    static updateStage(req, res) {
        const rawStage = req.body?.stage || req.body?.status;
        if (!rawStage) {
            return res.status(400).json({ success: false, error: 'Missing stage or status field' });
        }
        const targetStage = (0, order_events_service_1.normalizeOrderStatus)(String(rawStage));
        return handleStageTransition(req, res, targetStage);
    }
    // PATCH /api/delivery/orders/:id/location
    static async updateLocation(req, res) {
        try {
            const id = String(req.params.id || '');
            const lat = Number(req.body?.lat ?? req.body?.partner_lat);
            const lng = Number(req.body?.lng ?? req.body?.partner_lng);
            if (Number.isNaN(lat) || Number.isNaN(lng)) {
                return res.status(400).json({ success: false, error: 'Valid numeric lat and lng are required' });
            }
            const result = await order_events_service_1.OrderWorkflowService.updatePartnerLocation(id, lat, lng);
            if (!result.ok) {
                return res.status(result.status).json({ success: false, error: result.error });
            }
            return res.status(200).json({ success: true, order: result.order });
        }
        catch (error) {
            return res.status(500).json({ success: false, error: error.message });
        }
    }
}
exports.DeliveryController = DeliveryController;
