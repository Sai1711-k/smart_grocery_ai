import 'package:flutter/foundation.dart';
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  // Alias used by home_screen and other newer screens
  int get cartCount => itemCount;

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Alias used by cart_screen and payment_screen
  double get cartTotal => subtotal;

  double get deliveryFee => _items.isEmpty ? 0.0 : 40.0;

  double get tax => (subtotal * 0.05).roundToDouble();

  double get grandTotal => subtotal + deliveryFee + tax;

  /// Add a Product object directly (primary API)
  void addToCart(Product product, {int qty = 1}) {
    final index = _items.indexWhere(
        (i) => i.product.id == product.id || i.product.name == product.name);
    if (index >= 0) {
      _items[index].quantity += qty;
    } else {
      _items.add(CartItem(product: product, quantity: qty));
    }
    notifyListeners();
  }

  /// Add by individual fields (used by AI planner and other screens)
  void addToCartById({
    required String id,
    String? providerId,
    required String name,
    required double price,
    required String imageUrl,
    int qty = 1,
  }) {
    addToCart(
      Product(
        id: id,
        name: name,
        category: 'General',
        price: price,
        imageUrl: imageUrl,
        providerId: providerId,
      ),
      qty: qty,
    );
  }

  /// Returns quantity of a product in the cart by productId
  int quantityOf(String productId, [String? providerId]) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index >= 0) return _items[index].quantity;
    return 0;
  }

  /// Update quantity. Accepts optional providerId for compatibility.
  /// When newQty <= 0, removes the item.
  void updateQuantity(String productId, [dynamic arg2, dynamic arg3]) {
    // Support both signatures:
    //   updateQuantity(id, delta)  — 2 args
    //   updateQuantity(id, providerId, newQty)  — 3 args
    int delta;
    if (arg3 != null) {
      // 3-arg form: (id, providerId, newQty)
      // newQty is the absolute target quantity
      final newQty = arg3 as int;
      final index = _items.indexWhere(
          (i) => i.product.id == productId || i.product.name == productId);
      if (index >= 0) {
        if (newQty <= 0) {
          _items.removeAt(index);
        } else {
          _items[index].quantity = newQty;
        }
        notifyListeners();
      }
      return;
    }
    delta = arg2 as int;
    final index = _items.indexWhere(
        (i) => i.product.id == productId || i.product.name == productId);
    if (index >= 0) {
      _items[index].quantity += delta;
      if (_items[index].quantity <= 0) {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _items.removeWhere(
        (i) => i.product.id == productId || i.product.name == productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  Future<void> initialize() async {
    // No-op: cart is in-memory for now
  }
}
