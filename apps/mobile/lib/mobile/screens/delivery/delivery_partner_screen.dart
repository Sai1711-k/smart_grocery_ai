import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/core/providers/order_provider.dart';

class DeliveryPartnerScreen extends StatefulWidget {
  const DeliveryPartnerScreen({super.key});

  @override
  State<DeliveryPartnerScreen> createState() => _DeliveryPartnerScreenState();
}

class _DeliveryPartnerScreenState extends State<DeliveryPartnerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  Timer? _pollTimer;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<OrderProvider>();
      prov.fetchDeliveryQueue();
      _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (mounted) prov.fetchDeliveryQueue(silent: true);
      });
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _tabs.dispose();
    super.dispose();
  }

  String _nextEndpoint(String status) {
    switch (OrderModel.normalizeStatus(status)) {
      case 'pending':
        return 'accept';
      case 'accepted':
        return 'pack';
      case 'packing':
        return 'out-for-delivery';
      case 'out_for_delivery':
        return 'deliver';
      default:
        return '';
    }
  }

  String _nextActionLabel(String status) {
    switch (OrderModel.normalizeStatus(status)) {
      case 'pending':
        return 'Accept Order';
      case 'accepted':
        return 'Mark Packing';
      case 'packing':
        return 'Out for Delivery';
      case 'out_for_delivery':
        return 'Mark Delivered';
      default:
        return '';
    }
  }

  Future<void> _advanceOrder(OrderModel order) async {
    final endpoint = _nextEndpoint(order.status);
    if (endpoint.isEmpty) return;

    setState(() => _busyId = order.id);
    final auth = context.read<AuthProvider>();
    final partnerName = auth.user?.fullName ?? 'Delivery Partner';
    const partnerPhone = '+91 98765 43210';

    final err = await context.read<OrderProvider>().advanceDeliveryStage(
          orderId: order.id,
          endpoint: endpoint,
          partnerName: partnerName,
          partnerPhone: partnerPhone,
          lat: 12.9716,
          lng: 77.5946,
        );

    if (!mounted) return;
    setState(() => _busyId = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Order #${order.orderNumber} stage updated!'),
        backgroundColor: err != null ? AppTheme.danger : AppTheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<OrderProvider>();
    final all = prov.deliveryQueue;
    final pending = all.where((o) => OrderModel.normalizeStatus(o.status) == 'pending').toList();
    final active = all
        .where((o) => const {'accepted', 'packing', 'out_for_delivery'}
            .contains(OrderModel.normalizeStatus(o.status)))
        .toList();
    final completed = all
        .where((o) => const {'delivered', 'cancelled'}
            .contains(OrderModel.normalizeStatus(o.status)))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Partner Portal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => prov.fetchDeliveryQueue(),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'New (${pending.length})'),
            Tab(text: 'Active (${active.length})'),
            Tab(text: 'Done (${completed.length})'),
          ],
        ),
      ),
      body: prov.isLoading && all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [
                _buildQueueList(pending, prov),
                _buildQueueList(active, prov),
                _buildQueueList(completed, prov),
              ],
            ),
    );
  }

  Widget _buildQueueList(List<OrderModel> list, OrderProvider prov) {
    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => prov.fetchDeliveryQueue(),
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(
              child: Text(
                'No orders in this stage yet',
                style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => prov.fetchDeliveryQueue(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final o = list[i];
          final actionLabel = _nextActionLabel(o.status);
          final busy = _busyId == o.id;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('#${o.orderNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        o.statusLabel,
                        style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${o.customerName} • ₹${o.totalAmount.toStringAsFixed(0)} • ${DateFormat('hh:mm a').format(o.createdAt.toLocal())}',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text('📍 ${o.deliveryAddress}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary)),
                if (actionLabel.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: busy ? null : () => _advanceOrder(o),
                      child: Text(busy ? 'Updating...' : actionLabel),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
