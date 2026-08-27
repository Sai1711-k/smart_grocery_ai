import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/core/services/order_service.dart';

class OrdersScreen extends StatefulWidget {
  final String? initialOrderId;
  const OrdersScreen({super.key, this.initialOrderId});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    final result = await OrderService.instance.fetchHistory();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.success) {
        _orders = result.data ?? [];
      } else {
        _error = result.error;
      }
    });
    // If we have an initial order ID, expand it
    if (widget.initialOrderId != null) {
      // handled in the list via initial expansion
    }
  }

  List<Order> get _active =>
      _orders.where((o) => o.isActive).toList();

  List<Order> get _past =>
      _orders.where((o) => !o.isActive).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Text(_error!,
                      style:
                          const TextStyle(color: AppTheme.textSecondary)))
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _OrderList(
                      orders: _active,
                      emptyMessage:
                          'No active orders\nOrder some groceries!',
                      initialOrderId: widget.initialOrderId,
                    ),
                    _OrderList(
                      orders: _past,
                      emptyMessage: 'No past orders yet',
                    ),
                  ],
                ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  final String emptyMessage;
  final String? initialOrderId;

  const _OrderList({
    required this.orders,
    required this.emptyMessage,
    this.initialOrderId,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📦', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 16),
              Text(emptyMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (_, i) => _OrderCard(
          order: orders[i],
          initiallyExpanded: orders[i].id == initialOrderId,
        ),
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final Order order;
  final bool initiallyExpanded;

  const _OrderCard(
      {required this.order, this.initiallyExpanded = false});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final statusColor = o.isDelivered
        ? AppTheme.primary
        : o.isCancelled
            ? AppTheme.danger
            : AppTheme.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.orderNumber.isNotEmpty
                            ? o.orderNumber
                            : '#${o.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd MMM yyyy, hh:mm a')
                            .format(o.createdAt),
                        style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${o.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        o.statusLabel,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppTheme.textSecondary,
                ),
              ]),
            ),
          ),

          // Expanded items
          if (_expanded) ...[
            const Divider(height: 1),
            if (o.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No item details available',
                    style: TextStyle(
                        color: AppTheme.textSecondary)),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: o.items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final item = o.items[i];
                  return Row(children: [
                    Expanded(
                        child: Text(item.productName,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600))),
                    Text('×${item.quantity}',
                        style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13)),
                    const SizedBox(width: 12),
                    Text(
                        '₹${item.totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ]);
                },
              ),

            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    o.deliveryAddress.isNotEmpty
                        ? o.deliveryAddress
                        : 'Address not available',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(o.paymentMethod,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary)),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}
