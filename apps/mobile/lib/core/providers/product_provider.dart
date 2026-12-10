import 'package:flutter/foundation.dart' hide Category;
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/services/product_service.dart';

enum ProductStatus { initial, loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  final _service = ProductService.instance;

  List<Product> _allProducts = [];
  ProductStatus _status = ProductStatus.initial;
  String? _error;
  String _searchQuery = '';
  String? _selectedCategory;

  List<Product> get allProducts => _allProducts;
  ProductStatus get status => _status;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _status == ProductStatus.loading;

  /// Products after applying category filter + search
  List<Product> get filteredProducts {
    List<Product> result = List.from(_allProducts);

    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      result = _service.filterByCategory(result, _selectedCategory!);
    }

    if (_searchQuery.isNotEmpty) {
      result = _service.search(result, _searchQuery);
    }

    // Sort by category order (Vegetables and Fruits first) if no active search or filter
    if ((_selectedCategory == null || _selectedCategory!.isEmpty) && _searchQuery.isEmpty) {
      final categoryOrder = { for (int i = 0; i < Category.all.length; i++) Category.all[i].id: i };
      result.sort((a, b) {
        final aOrder = categoryOrder[a.category] ?? 999;
        final bOrder = categoryOrder[b.category] ?? 999;
        if (aOrder != bOrder) return aOrder.compareTo(bOrder);
        return a.name.compareTo(b.name);
      });
    }

    return result;
  }

  /// Featured products: healthy + in-stock, limited to 10
  List<Product> get featuredProducts => _allProducts
      .where((p) => p.healthScore >= 70 && !p.isOutOfStock)
      .take(10)
      .toList();

  // ─── Fetch ─────────────────────────────────────────────────────────────

  Future<void> fetchProducts({bool force = false}) async {
    if (_status == ProductStatus.loaded && !force) return;

    _status = ProductStatus.loading;
    _error = null;
    notifyListeners();

    final result = await _service.fetchProducts();

    if (result.success && result.data != null) {
      _allProducts = result.data!;
      _status = ProductStatus.loaded;
    } else {
      _error = result.error;
      _status = ProductStatus.error;
    }
    notifyListeners();
  }

  // ─── Filtering / searching ─────────────────────────────────────────────

  void selectCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    notifyListeners();
  }

  /// Products for a specific category (used by home screen sections)
  List<Product> forCategory(String category) =>
      _service.filterByCategory(_allProducts, category);
}
