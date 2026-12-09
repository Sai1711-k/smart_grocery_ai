import { Request, Response } from 'express';
import crypto from 'crypto';
import Razorpay from 'razorpay';

function getRazorpayCredentials() {
  const keyId = (process.env.RAZORPAY_KEY_ID || '').replace(/^["']|["']$/g, '').trim();
  const keySecret = (process.env.RAZORPAY_KEY_SECRET || '').replace(/^["']|["']$/g, '').trim();
  return { keyId, keySecret };
}

export class PaymentController {
  /**
   * STEP 1: Create a Razorpay Order (`POST /api/create-order`).
   * Validates minimum amount (>= 100 paise) and creates an order via Razorpay Orders API.
   */
  static async createOrder(req: Request, res: Response) {
    try {
      const { keyId, keySecret } = getRazorpayCredentials();
      if (!keyId || !keySecret) {
        return res.status(401).json({ error: 'Razorpay API credentials are not configured' });
      }

      const { amount, currency = 'INR', receipt } = req.body || {};
      const amountPaise = Math.round(Number(amount));

      if (!Number.isFinite(amountPaise) || amountPaise < 100) {
        return res.status(400).json({ error: 'Minimum order amount is 100 paise (₹1.00)' });
      }

      const razorpay = new Razorpay({
        key_id: keyId,
        key_secret: keySecret,
      });

      const order = await razorpay.orders.create({
        amount: amountPaise,
        currency: String(currency || 'INR').toUpperCase(),
        receipt: String(receipt || `rcpt_${Date.now()}`).slice(0, 40),
      });

      return res.status(200).json({
        order_id: order.id,
        amount: order.amount,
        currency: order.currency,
        key_id: keyId,
      });
    } catch (err: any) {
      const statusCode = err?.statusCode || err?.response?.status;
      const errMsg = err?.error?.description || err?.message || 'Failed to create Razorpay order';
      console.error('[Razorpay] createOrder error:', statusCode, errMsg);

      if (statusCode === 401 || /auth/i.test(errMsg)) {
        return res.status(401).json({ error: errMsg });
      }
      return res.status(500).json({ error: errMsg });
    }
  }

  /**
   * STEP 3: Verify Razorpay Payment Signature (`POST /api/verify-payment`).
   * Computes HMAC-SHA256(razorpay_order_id + "|" + razorpay_payment_id, KEY_SECRET).
   */
  static async verifyPayment(req: Request, res: Response) {
    try {
      const { keySecret } = getRazorpayCredentials();
      if (!keySecret) {
        return res.status(401).json({ verified: false, error: 'Razorpay key secret is not configured' });
      }

      const { razorpay_payment_id, razorpay_order_id, razorpay_signature } = req.body || {};
      if (!razorpay_payment_id || !razorpay_order_id || !razorpay_signature) {
        return res.status(400).json({
          verified: false,
          error: 'Missing required fields: razorpay_payment_id, razorpay_order_id, razorpay_signature',
        });
      }

      const expectedSignature = crypto
        .createHmac('sha256', keySecret)
        .update(`${razorpay_order_id}|${razorpay_payment_id}`)
        .digest('hex');

      const expectedBuf = Buffer.from(expectedSignature, 'utf8');
      const providedBuf = Buffer.from(String(razorpay_signature), 'utf8');

      const isMatch =
        expectedBuf.length === providedBuf.length &&
        crypto.timingSafeEqual(expectedBuf, providedBuf);

      if (!isMatch) {
        return res.status(400).json({
          verified: false,
          error: 'Payment signature verification failed',
        });
      }

      return res.status(200).json({
        verified: true,
        message: 'Payment signature verified successfully',
        razorpay_order_id,
        razorpay_payment_id,
      });
    } catch (err: any) {
      console.error('[Razorpay] verifyPayment error:', err);
      return res.status(500).json({ verified: false, error: err?.message || 'Payment verification error' });
    }
  }
}
