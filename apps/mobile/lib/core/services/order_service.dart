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

  /// Place a new order from the current cart contents.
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

  /// Fetch user's order history.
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

  /// Fetch a single order by ID.
  Future<ApiResult<Order>> fetchById(String id) async {
    final result = await _api.get('/orders/$id');
    if (result.success) {
      return ApiResult.ok(Order.fromJson(result.data!['data'] as Map<String, dynamic>));
    }
    return ApiResult.err(result.error);
  }
}
