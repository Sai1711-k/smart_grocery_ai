import { Router } from 'express';
import { requireAuth } from '../middleware/auth';
import { OrderController } from '../controllers/order.controller';

const router = Router();

router.use(requireAuth);

router.post('/checkout', OrderController.checkout);
router.get('/history', OrderController.getHistory);
router.get('/:id/stream', OrderController.streamOrder);
router.post('/:id/cancel', OrderController.cancelOrder);
router.get('/:id', OrderController.getOrderById);

export default router;
