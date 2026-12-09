import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';
import 'package:smart_grocery_ai/core/services/order_service.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

class PaymentScreen extends StatefulWidget {
  final double totalAmount;
  final String deliveryAddress;

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.deliveryAddress,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'Razorpay'; // 'Razorpay' | 'UPI' | 'Card' | 'COD'
  bool _placing = false;
  String? _coupon;
  double _discount = 0;
  final _couponCtrl = TextEditingController();
  late final Razorpay _razorpay;

  static const _deliveryFee = 40.0;
  static const _freeDeliveryThreshold = 499.0;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _couponCtrl.dispose();
    super.dispose();
  }

  double get _subtotal {
    final cart = context.read<CartProvider>();
    return cart.cartTotal;
  }

  double get _delivery =>
      _subtotal >= _freeDeliveryThreshold ? 0.0 : _deliveryFee;

  double get _total => _subtotal + _delivery - _discount;

  void _applyCoupon() {
    final code = _couponCtrl.text.trim().toUpperCase();
    if (code == 'FRESH10') {
      setState(() => _discount = _subtotal * 0.10);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ 10% discount applied!')),
      );
    } else if (code == 'SAVE50') {
      setState(() => _discount = 50);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ ₹50 discount applied!')),
      );
    } else {
      setState(() => _discount = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid coupon code')),
      );
    }
  }

  Future<void> _startCheckout() async {
    if (_method == 'COD') {
      await _placeOrder();
      return;
    }

    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Use the web checkout page for browser payments, or choose COD.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    final amountPaise = (_total * 100).round();
    if (amountPaise < 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimum online payment amount is ₹1 (100 paise).'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() => _placing = true);
    final auth = context.read<AuthProvider>();

    final orderRes = await OrderService.instance.createRazorpayOrder(
      amountPaise: amountPaise,
      currency: 'INR',
    );

    if (!mounted) return;
    if (!orderRes.success || orderRes.data == null) {
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderRes.error ?? 'Failed to initialize Razorpay order'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    final data = orderRes.data!;
    final keyId = AppConstants.razorpayKeyId.isNotEmpty
        ? AppConstants.razorpayKeyId
        : (data['key_id'] as String? ?? '');

    if (keyId.isEmpty) {
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Razorpay key ID is not configured'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    final options = {
      'key': keyId,
      'amount': data['amount'],
      'currency': data['currency'] ?? 'INR',
      'name': 'FreshCart Grocery',
      'description': 'Grocery Order Payment',
      'order_id': data['order_id'],
      'prefill': {
        'name': auth.user?.fullName ?? 'Customer',
        'email': auth.user?.email ?? '',
      },
      'theme': {'color': '#059669'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open Razorpay: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  Future<void> _handleRazorpaySuccess(PaymentSuccessResponse response) async {
    final paymentId = response.paymentId ?? '';
    final orderId = response.orderId ?? '';
    final signature = response.signature ?? '';

    final verifyRes = await OrderService.instance.verifyRazorpayPayment(
      paymentId: paymentId,
      orderId: orderId,
      signature: signature,
    );

    if (!mounted) return;
    if (!verifyRes.success) {
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(verifyRes.error ?? 'Payment signature verification failed'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    await _placeOrder();
  }

  void _handleRazorpayError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _placing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.message ?? 'Payment cancelled or failed'),
        backgroundColor: AppTheme.danger,
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('External wallet selected: ${response.walletName ?? ''}')),
    );
  }

  Future<void> _placeOrder() async {
    setState(() => _placing = true);
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();

    final result = await OrderService.instance.checkout(
      cartItems: cart.items.toList(),
      totalAmount: _total,
      subtotal: _subtotal,
      deliveryFee: _delivery,
      deliveryAddress: widget.deliveryAddress,
      customerName: auth.user?.fullName ?? 'Guest',
      customerEmail: auth.user?.email ?? '',
      paymentMethod: _method,
    );

    if (!mounted) return;
    setState(() => _placing = false);

    if (result.success) {
      cart.clearCart();
      final orderId = result.data?['order_id'] as String?;
      context.go(AppRoutes.orders, extra: {'orderId': orderId});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Order failed'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delivery address summary
            _InfoCard(
              icon: Icons.location_on_outlined,
              title: 'Delivering to',
              subtitle: widget.deliveryAddress,
            ),
            const SizedBox(height: 20),

            // Payment methods
            const Text('Payment Method',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),

            _PaymentOption(
              id: 'Razorpay',
              label: 'Razorpay Checkout',
              icon: '⚡',
              subtitle: 'UPI, Cards, NetBanking & Wallets',
              selected: _method == 'Razorpay',
              onTap: () => setState(() => _method = 'Razorpay'),
            ),
            _PaymentOption(
              id: 'UPI',
              label: 'UPI / QR Code',
              icon: '📱',
              subtitle: 'Google Pay, PhonePe, Paytm via Razorpay',
              selected: _method == 'UPI',
              onTap: () => setState(() => _method = 'UPI'),
            ),
            _PaymentOption(
              id: 'Card',
              label: 'Credit / Debit Card',
              icon: '💳',
              subtitle: 'Visa, Mastercard, RuPay via Razorpay',
              selected: _method == 'Card',
              onTap: () => setState(() => _method = 'Card'),
            ),
            _PaymentOption(
              id: 'COD',
              label: 'Cash on Delivery',
              icon: '💵',
              subtitle: 'Pay when delivered',
              selected: _method == 'COD',
              onTap: () => setState(() => _method = 'COD'),
            ),

            const SizedBox(height: 20),

            // Coupon
            const Text('Have a coupon?',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _couponCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Enter coupon code',
                    prefixIcon: Icon(Icons.local_offer_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _applyCoupon,
                child: const Text('Apply'),
              ),
            ]),

            const SizedBox(height: 24),

            // Order summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(children: [
                _SummaryRow('Subtotal',
                    '₹${_subtotal.toStringAsFixed(0)}'),
                const SizedBox(height: 8),
                _SummaryRow(
                  'Delivery',
                  _delivery == 0
                      ? 'FREE'
                      : '₹${_delivery.toStringAsFixed(0)}',
                  valueColor: _delivery == 0
                      ? AppTheme.primary
                      : AppTheme.textPrimary,
                ),
                if (_discount > 0) ...[
                  const SizedBox(height: 8),
                  _SummaryRow(
                    'Discount',
                    '-₹${_discount.toStringAsFixed(0)}',
                    valueColor: AppTheme.primary,
                  ),
                ],
                const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider()),
                _SummaryRow(
                    'Total', '₹${_total.toStringAsFixed(0)}',
                    isBold: true),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _placing ? null : _startCheckout,
              child: _placing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(
                      'Place Order · ₹${_total.toStringAsFixed(0)}'),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String id;
  final String label;
  final String icon;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              selected ? AppTheme.primaryLight : AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                selected ? AppTheme.primary : AppTheme.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12)),
              ],
            ),
          ),
          Radio<String>(
            value: id,
            groupValue: selected ? id : '',
            onChanged: (_) => onTap(),
            activeColor: AppTheme.primary,
          ),
        ]),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _InfoCard(
      {required this.icon,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Icon(icon, color: AppTheme.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                      fontSize: 12)),
              Text(subtitle,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppTheme.textPrimary)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value,
      {this.isBold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: isBold ? 16 : 14,
                fontWeight:
                    isBold ? FontWeight.w900 : FontWeight.w500,
                color: AppTheme.textSecondary)),
        Text(value,
            style: TextStyle(
                fontSize: isBold ? 16 : 14,
                fontWeight:
                    isBold ? FontWeight.w900 : FontWeight.w600,
                color: valueColor ?? AppTheme.textPrimary)),
      ],
    );
  }
}
