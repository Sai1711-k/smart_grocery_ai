import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/providers/order_provider.dart';

class OrdersScreen extends StatefulWidget {
  final String? initialOrderId;
  const OrdersScreen({super.key, this.initialOrderId});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  Timer? _livePoll;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<OrderProvider>();
      prov.fetchOrders();
      _livePoll = Timer.periodic(const Duration(seconds: 4), (_) {
        if (mounted) prov.fetchOrders(silent: true);
      });
    });
  }

  @override
  void dispose() {
    _livePoll?.cancel();
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProv = context.watch<OrderProvider>();
    final orders = orderProv.orders;
    final active = orders.where((o) => o.isActive).toList();
    final history = orders.where((o) => !o.isActive).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.deliveryPartner),
            icon: const Icon(Icons.local_shipping_outlined,
                color: Colors.white, size: 18),
            label: const Text('Partner',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: [
            Tab(text: 'Active (${active.length})'),
            Tab(text: 'History (${history.length})'),
          ],
        ),
      ),
      body: orderProv.isLoading && orders.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [
                _OrderList(
                  orders: active,
                  emptyEmoji: '📦',
                  emptyTitle: 'No active orders',
                  emptySubtitle:
                      'Orders progress live: Placed -> Accepted -> Packing -> Out for Delivery -> Delivered.',
                  initialOrderId: widget.initialOrderId,
                  onRefresh: () => orderProv.fetchOrders(),
                ),
                _OrderList(
                  orders: history,
                  emptyEmoji: '🛍️',
                  emptyTitle: 'No past orders',
                  emptySubtitle: 'Your delivered and cancelled orders appear here.',
                  initialOrderId: widget.initialOrderId,
                  onRefresh: () => orderProv.fetchOrders(),
                ),
              ],
            ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  final String emptyEmoji;
  final String emptyTitle;
  final String emptySubtitle;
  final String? initialOrderId;
  final Future<void> Function() onRefresh;

  const _OrderList({
    required this.orders,
    required this.emptyEmoji,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRefresh,
    this.initialOrderId,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 110),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(emptyEmoji, style: const TextStyle(fontSize: 56)),
                    const SizedBox(height: 16),
                    Text(emptyTitle,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(emptySubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _OrderCard(
          order: orders[i],
          initiallyExpanded:
              orders[i].id == initialOrderId || orders[i].orderNumber == initialOrderId,
        ),
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final Order order;
  final bool initiallyExpanded;
  const _OrderCard({required this.order, this.initiallyExpanded = false});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  late bool _expanded;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded || widget.order.isActive;
  }

  Color get _statusColor {
    switch (OrderModel.normalizeStatus(widget.order.status)) {
      case 'delivered':
        return AppTheme.primary;
      case 'out_for_delivery':
        return const Color(0xFF0284C7);
      case 'packing':
        return const Color(0xFF4F46E5);
      case 'accepted':
        return AppTheme.warning;
      case 'cancelled':
        return AppTheme.danger;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(o.createdAt.toLocal());

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: o.isActive ? AppTheme.primary.withOpacity(0.35) : AppTheme.border,
          width: o.isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${o.orderNumber}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          o.statusLabel,
                          style: TextStyle(
                            color: _statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(dateStr,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        o.deliveryPartnerName != null
                            ? 'Partner: ${o.deliveryPartnerName}'
                            : '${o.items.length} item${o.items.length == 1 ? '' : 's'} • ${o.paymentMethod}',
                        style: TextStyle(
                          color: o.deliveryPartnerName != null
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: o.deliveryPartnerName != null
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '₹${o.totalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _expanded ? Icons.expand_less : Icons.expand_more,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!o.isCancelled) ...[
                    _StageProgressBar(order: o),
                    const SizedBox(height: 14),
                  ],

                  if (o.deliveryPartnerName != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD1FAE5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.delivery_dining,
                              color: AppTheme.primary, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  o.deliveryPartnerName!,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                                Text(
                                  o.deliveryPartnerPhone ?? 'Partner assigned',
                                  style: const TextStyle(
                                      fontSize: 11, color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  const Text('Items',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  ...o.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.name} × ${item.quantity}',
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '₹${item.totalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('📍 ${o.deliveryAddress}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),

                  if (o.canCancel) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _cancelling
                            ? null
                            : () async {
                                setState(() => _cancelling = true);
                                final err = await context
                                    .read<OrderProvider>()
                                    .cancelOrder(o.id);
                                if (!mounted) return;
                                setState(() => _cancelling = false);
                                if (err != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(err)),
                                  );
                                }
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: const BorderSide(color: AppTheme.danger),
                        ),
                        child: Text(_cancelling ? 'Cancelling...' : 'Cancel Order'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StageProgressBar extends StatelessWidget {
  final Order order;
  const _StageProgressBar({required this.order});

  static const _steps = [
    ('pending', 'Placed', Icons.receipt_long),
    ('accepted', 'Accepted', Icons.check_circle_outline),
    ('packing', 'Packing', Icons.inventory_2_outlined),
    ('out_for_delivery', 'On Way', Icons.local_shipping_outlined),
    ('delivered', 'Delivered', Icons.home_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIdx = order.stageIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Live Delivery Stage',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 10),
        Row(
          children: List.generate(_steps.length, (i) {
            final done = i <= currentIdx;
            final step = _steps[i];
            return Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      if (i > 0)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: done ? AppTheme.primary : AppTheme.border,
                          ),
                        ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: done ? AppTheme.primary : AppTheme.border,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          step.$3,
                          size: 13,
                          color: done ? Colors.white : AppTheme.textSecondary,
                        ),
                      ),
                      if (i < _steps.length - 1)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i < currentIdx ? AppTheme.primary : AppTheme.border,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: done ? FontWeight.w800 : FontWeight.w500,
                      color: done ? AppTheme.primary : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}
