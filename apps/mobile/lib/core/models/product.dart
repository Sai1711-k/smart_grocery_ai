class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final String mealSection;
  final List<String> dietGoals;
  final bool inStock;
  final String unit;
  final int stockQuantity;
  final String? providerId;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    this.calories = 150,
    this.proteinG = 5.0,
    this.carbsG = 15.0,
    this.fatsG = 3.0,
    this.mealSection = 'Lunch',
    this.dietGoals = const ['balanced'],
    this.inStock = true,
    this.unit = '',
    this.stockQuantity = 100,
    this.providerId,
  });

  // Convenience getters used by UI
  bool get isOutOfStock => !inStock || stockQuantity <= 0;
  bool get isLowStock => inStock && stockQuantity > 0 && stockQuantity <= 5;
  int get healthScore => (calories < 100 ? 80 : calories < 200 ? 65 : 50);
  String get resolvedImageUrl => imageUrl;
  String get description => '';


  factory Product.fromJson(Map<String, dynamic> json) {
    final String rawUrl = json['image_url'] ?? json['imageUrl'] ?? '';
    final String resolvedUrl = resolveProductImage(rawUrl, json['name'] ?? 'Item');

    return Product(
      id: json['id']?.toString() ?? json['name']?.toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_') ?? 'prod_1',
      name: json['name'] ?? 'Grocery Product',
      category: json['category'] ?? 'General',
      price: (json['price'] as num?)?.toDouble() ?? 99.0,
      imageUrl: resolvedUrl,
      calories: (json['calories'] as num?)?.toInt() ?? 150,
      proteinG: (json['proteinG'] as num?)?.toDouble() ?? 5.0,
      carbsG: (json['carbsG'] as num?)?.toDouble() ?? 15.0,
      fatsG: (json['fatsG'] as num?)?.toDouble() ?? 3.0,
      mealSection: json['mealSection'] ?? 'Lunch',
      dietGoals: json['diet'] != null ? List<String>.from(json['diet']) : ['balanced'],
      inStock: json['in_stock'] ?? json['inStock'] ?? true,
      unit: json['unit'] as String? ?? '',
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 100,
      providerId: json['provider_id'] as String?,
    );
  }

  static String resolveProductImage(String rawUrl, String productName) {
    if (rawUrl.startsWith('http') && !rawUrl.contains('via.placeholder') && !rawUrl.contains('placehold')) {
      return rawUrl;
    }
    
    // Format studio photo filename
    final String cleanName = productName
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');

    if (cleanName.isNotEmpty) {
      return 'https://smart-grocery-ai-beige.vercel.app/images/products/$cleanName.png';
    }

    return 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&auto=format&fit=crop';
  }
}

// Category definitions used by home screen
class Category {
  final String id;
  final String name;
  final String emoji;
  final String colorHex;

  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorHex,
  });

  static const all = [
    Category(id: 'Vegetables', name: 'Vegetables', emoji: '🥦', colorHex: '#059669'),
    Category(id: 'Fruits', name: 'Fruits', emoji: '🍎', colorHex: '#EA580C'),
    Category(id: 'Dairy', name: 'Dairy', emoji: '🥛', colorHex: '#4F46E5'),
    Category(id: 'Bakery', name: 'Bakery', emoji: '🍞', colorHex: '#D97706'),
    Category(id: 'Meat', name: 'Meat & Fish', emoji: '🥩', colorHex: '#DC2626'),
    Category(id: 'Snacks', name: 'Snacks', emoji: '🍪', colorHex: '#7C3AED'),
    Category(id: 'Beverages', name: 'Beverages', emoji: '☕', colorHex: '#0891B2'),
    Category(id: 'Grains', name: 'Grains', emoji: '🌾', colorHex: '#CA8A04'),
  ];
}
