import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  // Direct getters so screens can use item.name, item.price, etc.
  String get id => product.id;
  String get name => product.name;
  double get price => product.price;
  String get imageUrl => product.imageUrl;
  String get resolvedImageUrl => product.resolvedImageUrl;
  String? get providerId => product.providerId;
  String get productName => product.name;

  double get totalPrice => product.price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product(
        id: json['product_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['product_name'] ?? json['name'] ?? '',
        category: json['category'] ?? 'General',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        imageUrl: json['product_image'] ?? json['imageUrl'] ?? '',
        providerId: json['provider_id'] as String?,
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_name': product.name,
      'product_id': product.id,
      'provider_id': product.providerId,
      'quantity': quantity,
      'unit_price': product.price,
      'total_price': totalPrice,
      'image_url': product.imageUrl,
    };
  }
}
