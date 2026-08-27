import 'package:smart_grocery_ai/core/models/cart_item.dart';
import 'api_service.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final _api = ApiService.instance;

  /// Fetch cart from backend. Only called when a real JWT is present.
  Future<ApiResult<List<CartItem>>> fetchCart() async {
    final result = await _api.get('/cart');
    if (result.success) {
      final list = (result.data?['data'] as List<dynamic>? ?? [])
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiResult.ok(list);
    }
    return ApiResult.err(result.error);
  }

  /// Upsert a cart item. quantity 0 removes it.
  Future<void> updateCart({
    required String productId,
    required String providerId,
    required int quantity,
  }) async {
    if (!_api.hasRealJwt) return; // local-only mode
    await _api.post('/cart', {
      'product_id': productId,
      'provider_id': providerId,
      'quantity': quantity,
    });
  }

  /// Clear entire cart on the backend.
  Future<void> clearCart() async {
    if (!_api.hasRealJwt) return;
    await _api.delete('/cart');
  }
}
