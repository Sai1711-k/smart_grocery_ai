import { Router } from 'express';
import { requireAuth } from '../middleware/auth';
import { DeliveryController } from '../controllers/delivery.controller';

const router = Router();

router.use(requireAuth);

router.get('/orders', DeliveryController.listQueue);
router.get('/stream', DeliveryController.streamQueue);
router.post('/orders/:id/accept', DeliveryController.acceptOrder);
router.post('/orders/:id/pack', DeliveryController.packOrder);
router.post('/orders/:id/out-for-delivery', DeliveryController.outForDelivery);
router.post('/orders/:id/deliver', DeliveryController.deliverOrder);
router.patch('/orders/:id/stage', DeliveryController.updateStage);
router.patch('/orders/:id/location', DeliveryController.updateLocation);

export default router;
