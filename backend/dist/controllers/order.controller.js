"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.OrderController = void 0;
const order_events_service_1 = require("../services/order-events.service");
class OrderController {
    // POST /api/orders/checkout
    static async checkout(req, res) {
        try {
            const user = req.user;
            const order = await order_events_service_1.OrderWorkflowService.createOrder(req.body || {}, user);
            return res.status(201).json({
                success: true,
                order_id: order.id,
                order_number: order.order_number,
                status: order.status,
                order,
                message: 'Order placed! Waiting for delivery partner to accept.',
            });
        }
        catch (error) {
            return res.status(500).json({ success: false, error: error.message || 'Failed to create order' });
        }
    }
    // GET /api/orders/history
    static async getHistory(req, res) {
        try {
            const orders = await order_events_service_1.OrderWorkflowService.getUserHistory(req.user);
            return res.status(200).json({ success: true, data: orders });
        }
        catch (error) {
            return res.status(500).json({ success: false, error: error.message });
        }
    }
    // GET /api/orders/:id
    static async getOrderById(req, res) {
        try {
            const id = String(req.params.id || '');
            const order = await order_events_service_1.OrderWorkflowService.getOrder(id);
            if (!order) {
                return res.status(404).json({ success: false, error: 'Order not found' });
            }
            return res.status(200).json({ success: true, data: order });
        }
        catch (error) {
            return res.status(500).json({ success: false, error: error.message });
        }
    }
    // POST /api/orders/:id/cancel
    static async cancelOrder(req, res) {
        try {
            const id = String(req.params.id || '');
            const result = await order_events_service_1.OrderWorkflowService.transitionStage({
                idOrNumber: id,
                targetStage: 'cancelled',
            });
            if (!result.ok) {
                return res.status(result.status).json({ success: false, error: result.error });
            }
            return res.status(200).json({ success: true, data: result.order });
        }
        catch (error) {
            return res.status(500).json({ success: false, error: error.message });
        }
    }
    // GET /api/orders/:id/stream (Real-time SSE stage & location stream)
    static async streamOrder(req, res) {
        const id = String(req.params.id || '');
        res.writeHead(200, {
            'Content-Type': 'text/event-stream',
            'Cache-Control': 'no-cache, no-transform',
            Connection: 'keep-alive',
            'X-Accel-Buffering': 'no',
        });
        res.flushHeaders?.();
        const currentOrder = await order_events_service_1.OrderWorkflowService.getOrder(id);
        if (currentOrder) {
            res.write(`data: ${JSON.stringify({ type: 'snapshot', order: currentOrder })}\n\n`);
        }
        else {
            res.write(`data: ${JSON.stringify({ type: 'not_found', id })}\n\n`);
        }
        const listener = (payload) => {
            res.write(`data: ${JSON.stringify(payload)}\n\n`);
        };
        const channelById = `order:${id}`;
        const channelByNum = currentOrder?.order_number && currentOrder.order_number !== id
            ? `order:${currentOrder.order_number}`
            : null;
        const channelByUuid = currentOrder?.id && currentOrder.id !== id
            ? `order:${currentOrder.id}`
            : null;
        order_events_service_1.orderEventsBus.on(channelById, listener);
        if (channelByNum)
            order_events_service_1.orderEventsBus.on(channelByNum, listener);
        if (channelByUuid)
            order_events_service_1.orderEventsBus.on(channelByUuid, listener);
        const heartbeat = setInterval(() => {
            res.write(`: heartbeat ${Date.now()}\n\n`);
        }, 20000);
        req.on('close', () => {
            clearInterval(heartbeat);
            order_events_service_1.orderEventsBus.off(channelById, listener);
            if (channelByNum)
                order_events_service_1.orderEventsBus.off(channelByNum, listener);
            if (channelByUuid)
                order_events_service_1.orderEventsBus.off(channelByUuid, listener);
        });
    }
}
exports.OrderController = OrderController;
