import 'package:flutter/material.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  final Map<String, bool> _toggles = {
    'order_updates': true,
    'offers': true,
    'low_stock': false,
    'ai_tips': true,
    'delivery': true,
  };

  static const _items = [
    (
      'order_updates',
      Icons.receipt_long_outlined,
      'Order Updates',
      'Placed, shipped, delivered alerts'
    ),
    (
      'offers',
      Icons.local_offer_outlined,
      'Offers & Discounts',
      'Flash deals and coupon codes'
    ),
    (
      'low_stock',
      Icons.inventory_2_outlined,
      'Low Stock Alerts',
      'When your favourites run out'
    ),
    (
      'ai_tips',
      Icons.auto_awesome,
      'AI Diet Tips',
      'Weekly personalised suggestions'
    ),
    (
      'delivery',
      Icons.delivery_dining_outlined,
      'Delivery Updates',
      'Real-time delivery tracking'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: _items.mapIndexed((i, item) {
                final (key, icon, title, subtitle) = item;
                return Column(
                  children: [
                    SwitchListTile(
                      secondary: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon,
                            size: 18, color: AppTheme.primary),
                      ),
                      title: Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                      subtitle: Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary)),
                      value: _toggles[key] ?? false,
                      activeColor: AppTheme.primary,
                      onChanged: (v) =>
                          setState(() => _toggles[key] = v),
                    ),
                    if (i < _items.length - 1)
                      const Divider(height: 1, indent: 68),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// Simple indexed map extension
extension _IndexedIterable<T> on Iterable<T> {
  Iterable<R> mapIndexed<R>(R Function(int i, T e) f) sync* {
    var i = 0;
    for (final e in this) {
      yield f(i++, e);
    }
  }
}
