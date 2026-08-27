import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];
  Timer? _timer;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  List<OrderModel> get activeOrders => _orders.where((o) => o.status != 'cancelled' && o.status != 'delivered').toList();

  List<OrderModel> get historyOrders => _orders.where((o) => o.status == 'cancelled' || o.status == 'delivered').toList();

  OrderProvider() {
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      bool changed = false;
      for (var order in _orders) {
        if (order.status != 'cancelled' && order.status != 'delivered') {
          if (order.remainingSecondsIn25MinWindow <= 0) {
            order.status = 'delivered';
            changed = true;
          }
        }
      }
      if (changed) {
        notifyListeners();
      }
    });
  }

  Future<OrderModel> createOrder({
    required String customerName,
    required String deliveryAddress,
    required String paymentMethod,
    required double totalAmount,
    required double subtotal,
    required double tax,
    required List<dynamic> cartItems,
  }) async {
    final newOrder = OrderModel(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: 'GRO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: customerName,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      totalAmount: totalAmount,
      subtotal: subtotal,
      tax: tax,
      status: 'pending',
      createdAt: DateTime.now(),
      items: [],
    );

    _orders.insert(0, newOrder);
    notifyListeners();

    // Submit asynchronously to backend API
    ApiService.placeOrder(newOrder);

    return newOrder;
  }

  void cancelOrder(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId || o.orderNumber == orderId);
    if (index >= 0) {
      _orders[index].status = 'cancelled';
      notifyListeners();
    }
  }

  void removeOrderFromHistory(String orderId) {
    _orders.removeWhere((o) => o.id == orderId || o.orderNumber == orderId);
    notifyListeners();
  }

  void clearAllHistory() {
    _orders.removeWhere((o) => o.status == 'cancelled' || o.status == 'delivered');
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
