import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/providers/order_provider.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';

class OrderTrackingScreen extends StatefulWidget {
  final OrderModel order;
  final VoidCallback onBack;

  const OrderTrackingScreen({
    super.key,
    required this.order,
    required this.onBack,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<OrderProvider>();
      prov.refreshSingleOrder(widget.order.id);
      _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (mounted) prov.refreshSingleOrder(widget.order.id);
      });
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final currentOrder = orderProvider.orders.firstWhere(
      (o) => o.id == widget.order.id || o.orderNumber == widget.order.orderNumber,
      orElse: () => widget.order,
    );

    final stageIdx = currentOrder.stageIndex;
    final stages = [
      ('Order Placed', 'Waiting for delivery partner acceptance', currentOrder.createdAt),
      (
        'Partner Accepted',
        currentOrder.deliveryPartnerName != null
            ? '${currentOrder.deliveryPartnerName} accepted your order'
            : 'Partner will be assigned shortly',
        currentOrder.acceptedAt,
      ),
      ('Packing Items', 'Fresh groceries are being packed', currentOrder.packedAt),
      ('Out for Delivery', 'Partner is on the way to your address', currentOrder.outForDeliveryAt),
      ('Delivered', 'Order completed at your doorstep', currentOrder.deliveredAt),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBack,
        ),
        title: Text('Order #${currentOrder.orderNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => orderProvider.refreshSingleOrder(currentOrder.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD1FAE5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LIVE DELIVERY STATUS',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: AppTheme.primary)),
                const SizedBox(height: 6),
                Text(
                  currentOrder.statusLabel,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                if (currentOrder.deliveryPartnerName != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Delivery Partner: ${currentOrder.deliveryPartnerName} (${currentOrder.deliveryPartnerPhone ?? ""})',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Stage-by-Stage Timeline',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 16),
                ...List.generate(stages.length, (i) {
                  final done = !currentOrder.isCancelled && i <= stageIdx;
                  final st = stages[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: done ? AppTheme.primary : AppTheme.border,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color: done ? Colors.white : AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                st.$1,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: done ? AppTheme.textPrimary : AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                st.$2,
                                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (st.$3 != null)
                          Text(
                            DateFormat('hh:mm a').format(st.$3!.toLocal()),
                            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
