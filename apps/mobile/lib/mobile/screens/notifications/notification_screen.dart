import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:smart_grocery_ai/core/providers/notification_provider.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifs = context.watch<NotificationProvider>();
    final items = notifs.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                context.read<NotificationProvider>().markAllRead();
              },
              child: const Text('Mark all read', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 64, color: AppTheme.textSecondary.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('No new notifications', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Dismissible(
                  key: Key(item.id),
                  onDismissed: (_) {
                    context.read<NotificationProvider>().markAsRead(item.id);
                  },
                  background: Container(
                    color: AppTheme.primary,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.check, color: Colors.white),
                  ),
                  child: Container(
                    color: item.isRead ? Colors.transparent : AppTheme.primaryLight.withOpacity(0.3),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: _getColor(item.type).withOpacity(0.15),
                        child: Icon(_getIcon(item.type), color: _getColor(item.type)),
                      ),
                      title: Text(item.title, style: TextStyle(fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(item.message, style: const TextStyle(color: AppTheme.textSecondary)),
                          const SizedBox(height: 4),
                          Text(timeago.format(item.time), style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                        ],
                      ),
                      onTap: () {
                        context.read<NotificationProvider>().markAsRead(item.id);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  IconData _getIcon(String type) {
    if (type == 'offer') return Icons.local_offer_outlined;
    if (type == 'stock') return Icons.inventory_2_outlined;
    return Icons.local_shipping_outlined;
  }

  Color _getColor(String type) {
    if (type == 'offer') return AppTheme.warning;
    if (type == 'stock') return AppTheme.danger;
    return AppTheme.primary;
  }
}
