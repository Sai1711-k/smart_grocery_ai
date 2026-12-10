import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final String type; // 'offer', 'stock', 'order'
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.isRead = false,
  });
}

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];
  Timer? _timer;
  final _random = Random();

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  NotificationProvider() {
    _startMockGenerator();
  }

  void _startMockGenerator() {
    // Generate a new fake notification every 20-40 seconds for demonstration
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _generateRandomNotification();
    });
    
    // Add some initial ones
    _notifications.add(AppNotification(
      id: '1',
      title: '🎉 20% off all Fresh Fruits!',
      message: 'Use code FRESH20 at checkout today.',
      time: DateTime.now().subtract(const Duration(minutes: 5)),
      type: 'offer',
    ));
    _notifications.add(AppNotification(
      id: '2',
      title: '🚚 Your order is out for delivery',
      message: 'Arriving in approximately 10 minutes.',
      time: DateTime.now().subtract(const Duration(minutes: 12)),
      type: 'order',
    ));
    notifyListeners();
  }

  void _generateRandomNotification() {
    final types = ['offer', 'stock', 'order'];
    final type = types[_random.nextInt(types.length)];
    String title = '';
    String message = '';

    if (type == 'offer') {
      title = '🔥 Flash Sale!';
      message = 'Buy 1 Get 1 Free on selected Dairy products for the next hour.';
    } else if (type == 'stock') {
      title = '🍎 Apples are running low';
      message = 'Only 5 kg left in your local store. Restocking tomorrow.';
    } else {
      title = '✅ Order Delivered';
      message = 'Your groceries have been safely left at the door.';
    }

    _notifications.insert(0, AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      time: DateTime.now(),
      type: type,
    ));
    notifyListeners();
  }

  void markAllRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void markAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
