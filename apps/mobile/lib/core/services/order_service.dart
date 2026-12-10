import 'package:smart_grocery_ai/core/models/cart_item.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'api_service.dart';

class OrderService {
  OrderService._();
  static final OrderService instance = OrderService._();

  final _api = ApiService.instance;

  /// Create a Razorpay order via the backend (`POST /api/create-order`).
  Future<ApiResult<Map<String, dynamic>>> createRazorpayOrder({
    required int amountPaise,
    String currency = 'INR',
    String? receipt,
  }) async {
    final result = await _api.post('/create-order', {
      'amount': amountPaise,
      'currency': currency,
      'receipt': receipt ?? 'mob_rcpt_${DateTime.now().millisecondsSinceEpoch}',
    });
    if (result.success && result.data != null) {
      return ApiResult.ok(result.data!);
    }
    return ApiResult.err(result.error);
  }

  /// Verify a Razorpay payment signature via the backend (`POST /api/verify-payment`).
  Future<ApiResult<Map<String, dynamic>>> verifyRazorpayPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    final result = await _api.post('/verify-payment', {
      'razorpay_payment_id': paymentId,
      'razorpay_order_id': orderId,
      'razorpay_signature': signature,
    });
    if (result.success && result.data?['verified'] == true) {
      return ApiResult.ok(result.data!);
    }
    return ApiResult.err(result.error ?? 'Payment verification failed');
  }

  /// Place a new order in 'pending' stage.
  Future<ApiResult<Map<String, dynamic>>> checkout({
    required List<CartItem> cartItems,
    required double totalAmount,
    required double subtotal,
    required double deliveryFee,
    required String deliveryAddress,
    required String customerName,
    required String customerEmail,
    required String paymentMethod,
  }) async {
    final result = await _api.post('/orders/checkout', {
      'cartItems': cartItems
          .map((i) => {
                'product_id': i.id,
                'provider_id': i.providerId,
                'product_name': i.name,
                'product_image': i.imageUrl,
                'quantity': i.quantity,
                'price': i.price,
              })
          .toList(),
      'totalAmount': totalAmount,
      'subtotal': subtotal,
      'tax': (totalAmount - subtotal - deliveryFee).clamp(0, double.infinity),
      'deliveryFee': deliveryFee,
      'deliveryAddress': deliveryAddress,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'paymentMethod': paymentMethod,
    });
    if (result.success) return ApiResult.ok(result.data!);
    return ApiResult.err(result.error);
  }

  /// Fetch user's order history with live stages & partner details.
  Future<ApiResult<List<Order>>> fetchHistory() async {
    final result = await _api.get('/orders/history');
    if (result.success) {
      final list = (result.data?['data'] as List<dynamic>? ?? [])
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResult.ok(list);
    }
    return ApiResult.err(result.error);
  }

  /// Fetch a single order by ID or order number.
  Future<ApiResult<Order>> fetchById(String id) async {
    final result = await _api.get('/orders/$id');
    if (result.success) {
      return ApiResult.ok(Order.fromJson(result.data!['data'] as Map<String, dynamic>));
    }
    return ApiResult.err(result.error);
  }

  /// Cancel order while pending or accepted.
  Future<ApiResult<Order>> cancelOrder(String id) async {
    final result = await _api.post('/orders/$id/cancel', {});
    if (result.success && result.data?['data'] != null) {
      return ApiResult.ok(Order.fromJson(result.data!['data'] as Map<String, dynamic>));
    }
    return ApiResult.err(result.error ?? 'Could not cancel order');
  }

  // ??? Delivery Partner Stage Endpoints ???????????????????????????????????????

  Future<ApiResult<List<Order>>> fetchDeliveryOrders() async {
    final result = await _api.get('/delivery/orders');
    if (result.success) {
      final list = (result.data?['orders'] as List<dynamic>? ?? [])
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResult.ok(list);
    }
    return ApiResult.err(result.error);
  }

  Future<ApiResult<Order>> advanceDeliveryStage({
    required String orderId,
    required String endpoint, // 'accept' | 'pack' | 'out-for-delivery' | 'deliver'
    required String partnerName,
    required String partnerPhone,
    double? lat,
    double? lng,
  }) async {
    final result = await _api.post('/delivery/orders/$orderId/$endpoint', {
      'partner_name': partnerName,
      'partner_phone': partnerPhone,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    });
    if (result.success && (result.data?['order'] ?? result.data?['data']) != null) {
      final raw = (result.data!['order'] ?? result.data!['data']) as Map<String, dynamic>;
      return ApiResult.ok(Order.fromJson(raw));
    }
    return ApiResult.err(result.error ?? 'Stage transition failed');
  }
}
