import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:smart_grocery_ai/core/models/cart_item.dart';
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final _service = OrderService.instance;

  List<OrderModel> _orders = [];
  List<OrderModel> _deliveryQueue = [];
  bool _loading = false;
  Timer? _syncTimer;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<OrderModel> get deliveryQueue => List.unmodifiable(_deliveryQueue);
  bool get isLoading => _loading;

  List<OrderModel> get activeOrders => _orders.where((o) => o.isActive).toList();
  List<OrderModel> get historyOrders => _orders.where((o) => !o.isActive).toList();

  Future<void> fetchOrders({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      notifyListeners();
    }
    final res = await _service.fetchHistory();
    if (res.success && res.data != null) {
      _orders = res.data!;
    }
    _loading = false;
    notifyListeners();
  }

  Future<OrderModel?> refreshSingleOrder(String orderId) async {
    final res = await _service.fetchById(orderId);
    if (res.success && res.data != null) {
      final updated = res.data!;
      final idx = _orders.indexWhere((o) => o.id == updated.id || o.orderNumber == updated.orderNumber);
      if (idx >= 0) {
        _orders[idx] = updated;
      } else {
        _orders.insert(0, updated);
      }
      notifyListeners();
      return updated;
    }
    return null;
  }

  void startLiveSync({String? focusOrderId}) {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (focusOrderId != null) {
        refreshSingleOrder(focusOrderId);
      } else {
        fetchOrders(silent: true);
      }
    });
  }

  void stopLiveSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  Future<OrderModel> createOrder({
    required String customerName,
    String customerEmail = '',
    required String deliveryAddress,
    required String paymentMethod,
    required double totalAmount,
    required double subtotal,
    required double tax,
    List<dynamic> cartItems = const [],
  }) async {
    final normalizedItems = cartItems.map<CartItem>((e) {
      if (e is CartItem) return e;
      final m = e as Map<String, dynamic>;
      final name = (m['product_name'] ?? m['name'] ?? 'Grocery Item').toString();
      final price = (m['price'] ?? m['unit_price'] ?? 0) as num;
      return CartItem(
        product: Product(
          id: (m['product_id'] ?? m['id'] ?? name).toString(),
          name: name,
          category: (m['category'] ?? 'General').toString(),
          price: price.toDouble(),
          imageUrl: (m['product_image'] ?? m['image_url'] ?? '').toString(),
          providerId: m['provider_id']?.toString(),
        ),
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
      );
    }).toList();

    final res = await _service.checkout(
      cartItems: normalizedItems,
      totalAmount: totalAmount,
      subtotal: subtotal,
      deliveryFee: (totalAmount - subtotal - tax).clamp(0, double.infinity),
      deliveryAddress: deliveryAddress,
      customerName: customerName,
      customerEmail: customerEmail,
      paymentMethod: paymentMethod,
    );

    if (res.success && res.data != null) {
      final orderJson = res.data!['order'] as Map<String, dynamic>?;
      final created = orderJson != null
          ? OrderModel.fromJson(orderJson)
          : OrderModel(
              id: (res.data!['order_id'] ?? 'ord_${DateTime.now().millisecondsSinceEpoch}').toString(),
              orderNumber: (res.data!['order_number'] ?? 'ORD-${DateTime.now().millisecondsSinceEpoch}').toString(),
              customerName: customerName,
              customerEmail: customerEmail,
              deliveryAddress: deliveryAddress,
              paymentMethod: paymentMethod,
              totalAmount: totalAmount,
              subtotal: subtotal,
              tax: tax,
              status: 'pending',
              createdAt: DateTime.now(),
              items: normalizedItems,
            );
      _orders.insert(0, created);
      notifyListeners();
      return created;
    }

    final fallbackOrder = OrderModel(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: customerName,
      customerEmail: customerEmail,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      totalAmount: totalAmount,
      subtotal: subtotal,
      tax: tax,
      status: 'pending',
      createdAt: DateTime.now(),
      items: normalizedItems,
    );
    _orders.insert(0, fallbackOrder);
    notifyListeners();
    return fallbackOrder;
  }

  Future<String?> cancelOrder(String orderId) async {
    final res = await _service.cancelOrder(orderId);
    if (res.success && res.data != null) {
      final idx = _orders.indexWhere((o) => o.id == orderId || o.orderNumber == orderId);
      if (idx >= 0) _orders[idx] = res.data!;
      notifyListeners();
      return null;
    }
    return res.error;
  }

  Future<void> fetchDeliveryQueue({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      notifyListeners();
    }
    final res = await _service.fetchDeliveryOrders();
    if (res.success && res.data != null) {
      _deliveryQueue = res.data!;
    }
    _loading = false;
    notifyListeners();
  }

  Future<String?> advanceDeliveryStage({
    required String orderId,
    required String endpoint,
    required String partnerName,
    required String partnerPhone,
    double? lat,
    double? lng,
  }) async {
    final res = await _service.advanceDeliveryStage(
      orderId: orderId,
      endpoint: endpoint,
      partnerName: partnerName,
      partnerPhone: partnerPhone,
      lat: lat,
      lng: lng,
    );
    if (res.success && res.data != null) {
      final updated = res.data!;
      final dqIdx = _deliveryQueue.indexWhere((o) => o.id == updated.id);
      if (dqIdx >= 0) _deliveryQueue[dqIdx] = updated;
      final oIdx = _orders.indexWhere((o) => o.id == updated.id);
      if (oIdx >= 0) _orders[oIdx] = updated;
      notifyListeners();
      return null;
    }
    return res.error ?? 'Failed to advance stage';
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }
}
