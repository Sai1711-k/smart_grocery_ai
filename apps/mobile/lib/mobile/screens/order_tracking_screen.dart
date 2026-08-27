import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/providers/order_provider.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onBack;

  const OrderTrackingScreen({
    super.key,
    required this.order,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    // Fetch updated order instance
    final currentOrder = orderProvider.orders.firstWhere((o) => o.id == order.id || o.orderNumber == order.orderNumber, orElse: () => order);
    final remainingSecs = currentOrder.remainingSecondsIn25MinWindow;

    final mins = remainingSecs ~/ 60;
    final secs = remainingSecs % 60;
    final timerDisplay = '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: onBack,
        ),
        title: Column(
          children: [
            const Text('Live Order Tracking', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
            Text(currentOrder.orderNumber, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 25-MINUTE LIVE DELIVERY BANNER CARD
            if (currentOrder.status != 'cancelled')
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF059669),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              remainingSecs > 0 ? '25-Minute Express Delivery Active' : '🎉 Order Delivered Successfully',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF065F46)),
                            ),
                          ],
                        ),
                        if (remainingSecs > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '⏱️ $timerDisplay',
                              style: GoogleFonts.firaCode(fontWeight: FontWeight.w900, color: const Color(0xFF059669), fontSize: 13),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      remainingSecs > 0
                          ? 'Your fresh grocery bundle is on the way to ${currentOrder.deliveryAddress} and arriving in $timerDisplay minutes.'
                          : 'Package handed over at Chettipedu, Thandalam. Thank you for ordering!',
                      style: const TextStyle(color: Color(0xFF047857), fontSize: 12, height: 1.4),
                    ),
                    const SizedBox(height: 16),

                    if (remainingSecs > 0)
                      OutlinedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Cancel Order?'),
                              content: const Text('Are you sure you want to cancel this order? You will receive a 100% instant refund.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep Order')),
                                ElevatedButton(
                                  onPressed: () {
                                    orderProvider.cancelOrder(currentOrder.id);
                                    Navigator.pop(ctx);
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, foregroundColor: Colors.white),
                                  child: const Text('Cancel Order'),
                                ),
                              ],
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.pink,
                          side: const BorderSide(color: Colors.pink),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Cancel Order (Instant Refund)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                  ],
                ),
              ),

            if (currentOrder.status == 'cancelled')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.pink.shade200),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('❌ Order Cancelled', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.pink, fontSize: 15)),
                    SizedBox(height: 4),
                    Text('100% refund initiated to your payment method (credited within 24 hours).', style: TextStyle(color: Colors.pink, fontSize: 12)),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Order History Action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('MY ORDERS & HISTORY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
                if (orderProvider.historyOrders.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      orderProvider.clearAllHistory();
                    },
                    child: const Text('Clear History', style: TextStyle(color: Colors.pink, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            Column(
              children: orderProvider.orders.map((o) {
                final isCurrent = o.id == currentOrder.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isCurrent ? Colors.white : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isCurrent ? const Color(0xFF059669) : Colors.transparent),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('₹${o.totalAmount.toInt()} • ${o.paymentMethod}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: o.status == 'cancelled' ? Colors.pink.shade100 : const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          o.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: o.status == 'cancelled' ? Colors.pink : const Color(0xFF059669),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
