import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/models/order.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

/// Generic result wrapper used by all service methods
class ApiResult<T> {
  final T? data;
  final String? error;
  final bool success;

  const ApiResult._({this.data, this.error, required this.success});

  factory ApiResult.ok(T data) => ApiResult._(data: data, success: true);
  factory ApiResult.err(String? error) =>
      ApiResult._(error: error ?? 'Unknown error', success: false);
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String? _token;

  void setToken(String? token) => _token = token;

  bool get hasRealJwt => _token != null && _token!.length > 20;

  Future<ApiResult<Map<String, dynamic>>> delete(String path) async {
    try {
      final uri = Uri.parse('${AppConstants.apiUrl}$path');
      final response = await http
          .delete(uri, headers: _headers)
          .timeout(AppConstants.requestTimeout);
      return _parse(response);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<ApiResult<Map<String, dynamic>>> get(String path) async {
    try {
      final uri = Uri.parse('${AppConstants.apiUrl}$path');
      final response = await http
          .get(uri, headers: _headers)
          .timeout(AppConstants.requestTimeout);
      return _parse(response);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  Future<ApiResult<Map<String, dynamic>>> post(
      String path, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('${AppConstants.apiUrl}$path');
      final response = await http
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(AppConstants.requestTimeout);
      return _parse(response);
    } catch (e) {
      return ApiResult.err(e.toString());
    }
  }

  ApiResult<Map<String, dynamic>> _parse(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResult.ok(data);
      }
      return ApiResult.err(
          data['error'] as String? ?? 'Request failed (${response.statusCode})');
    } catch (_) {
      return ApiResult.err('Invalid response from server');
    }
  }

  // ─── Legacy static methods (kept for backward compatibility) ─────────────

  static const String baseUrl = AppConstants.apiUrl;

  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List productsJson = data['data'];
          return productsJson.map((item) => Product.fromJson(item)).toList();
        }
      }
    } catch (e) {
      // fall back to static products
    }
    return getFallbackStudioProducts();
  }

  static Future<Map<String, dynamic>?> placeOrder(OrderModel order) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(order.toJson()),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      }
    } catch (e) {
      // Offline fallback
    }
    return {'success': true, 'order': order.toJson()};
  }

  // Updated Catalog Items matching website database 1-to-1 + New Real Items
  static List<Product> getFallbackStudioProducts() {
    return [
      // 🍎 Fresh Fruits
      Product(id: 'p1', name: 'Fresh Organic Strawberries', category: 'Fruits', price: 250, imageUrl: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80', calories: 32, proteinG: 0.7, carbsG: 7.7, fatsG: 0.3, mealSection: 'Snacks', dietGoals: ['vegan', 'weight-loss', 'balanced']),
      Product(id: 'p2', name: 'Premium Blueberries', category: 'Fruits', price: 300, imageUrl: 'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80', calories: 57, proteinG: 0.7, carbsG: 14, fatsG: 0.3, mealSection: 'Snacks', dietGoals: ['vegan', 'weight-loss', 'keto']),
      Product(id: 'p3', name: 'Red Delicious Apple', category: 'Fruits', price: 150, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Red_Delicious_Apple.png', calories: 95, proteinG: 0.5, carbsG: 25, fatsG: 0.3, mealSection: 'Snacks', dietGoals: ['vegan', 'balanced', 'weight-loss']),
      Product(id: 'p4', name: 'Fresh Robusta Banana', category: 'Fruits', price: 60, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Robusta_Banana.png', calories: 105, proteinG: 1.3, carbsG: 27, fatsG: 0.3, mealSection: 'Snacks', dietGoals: ['vegan', 'balanced', 'high-protein']),
      Product(id: 'p5', name: 'Alphonso Mango', category: 'Fruits', price: 200, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Alphonso_Mango.png', calories: 135, proteinG: 1.1, carbsG: 35, fatsG: 0.6, mealSection: 'Snacks', dietGoals: ['vegan', 'balanced']),
      Product(id: 'p6', name: 'Nagpur Oranges', category: 'Fruits', price: 120, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Nagpur_Oranges.png', calories: 62, proteinG: 1.2, carbsG: 15, fatsG: 0.2, mealSection: 'Snacks', dietGoals: ['vegan', 'balanced', 'weight-loss']),
      Product(id: 'p7', name: 'Sweet Watermelon', category: 'Fruits', price: 80, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Sweet_Watermelon.png', calories: 85, proteinG: 1.7, carbsG: 21, fatsG: 0.4, mealSection: 'Snacks', dietGoals: ['vegan', 'weight-loss', 'balanced']),

      // 🥦 Fresh Vegetables
      Product(id: 'p8', name: 'Hass Avocado', category: 'Vegetables', price: 350, imageUrl: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80', calories: 160, proteinG: 2.0, carbsG: 8.5, fatsG: 14.7, mealSection: 'Lunch', dietGoals: ['vegan', 'keto', 'balanced']),
      Product(id: 'p9', name: 'Fresh Red Bell Peppers', category: 'Vegetables', price: 120, imageUrl: 'https://images.unsplash.com/photo-1563514253328-9c2757ac54b4?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80', calories: 31, proteinG: 1.0, carbsG: 6, fatsG: 0.3, mealSection: 'Dinner', dietGoals: ['vegan', 'keto', 'weight-loss']),
      Product(id: 'p10', name: 'Fresh Hybrid Tomato', category: 'Vegetables', price: 40, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Hybrid_Tomato.png', calories: 22, proteinG: 1.1, carbsG: 4.8, fatsG: 0.2, mealSection: 'Lunch', dietGoals: ['vegan', 'weight-loss', 'balanced']),
      Product(id: 'p11', name: 'New Crop Potato', category: 'Vegetables', price: 30, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/New_Crop_Potato.png', calories: 110, proteinG: 3.0, carbsG: 26, fatsG: 0.2, mealSection: 'Lunch', dietGoals: ['vegan', 'balanced']),
      Product(id: 'p12', name: 'Fresh Spinach Bunch', category: 'Vegetables', price: 20, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Spinach_Bunch.png', calories: 23, proteinG: 2.9, carbsG: 3.6, fatsG: 0.4, mealSection: 'Dinner', dietGoals: ['vegan', 'keto', 'high-protein', 'balanced', 'weight-loss']),
      Product(id: 'p13', name: 'Green Broccoli', category: 'Vegetables', price: 150, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Green_Broccoli.png', calories: 55, proteinG: 3.7, carbsG: 11, fatsG: 0.6, mealSection: 'Lunch', dietGoals: ['vegan', 'keto', 'high-protein', 'weight-loss', 'balanced']),
      Product(id: 'p14', name: 'Organic Carrot', category: 'Vegetables', price: 50, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Organic_Carrot.png', calories: 41, proteinG: 0.9, carbsG: 10, fatsG: 0.2, mealSection: 'Lunch', dietGoals: ['vegan', 'balanced', 'weight-loss']),

      // 🥩 Meat & Fish
      Product(id: 'p15', name: 'Fresh Chicken Breast 500g', category: 'Meat', price: 280, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Chicken_Breast_500g.png', calories: 165, proteinG: 31, carbsG: 0, fatsG: 3.6, mealSection: 'Lunch', dietGoals: ['high-protein', 'keto', 'weight-loss', 'balanced']),
      Product(id: 'p16', name: 'Fresh Mutton Keema 500g', category: 'Meat', price: 650, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Mutton_Keema_500g.png', calories: 250, proteinG: 26, carbsG: 0, fatsG: 16, mealSection: 'Dinner', dietGoals: ['high-protein', 'keto', 'balanced']),
      Product(id: 'p17', name: 'Fresh Rohu Fish 1kg', category: 'Meat', price: 300, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Rohu_Fish_1kg.png', calories: 180, proteinG: 28, carbsG: 0, fatsG: 7, mealSection: 'Dinner', dietGoals: ['high-protein', 'keto', 'weight-loss', 'balanced']),

      // 🥛 Dairy & Eggs
      Product(id: 'p18', name: 'Full Cream Milk 1L', category: 'Dairy', price: 66, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Full_Cream_Milk_1L.png', calories: 620, proteinG: 32, carbsG: 48, fatsG: 35, mealSection: 'Breakfast', dietGoals: ['high-protein', 'balanced']),
      Product(id: 'p19', name: 'Amul Salted Butter', category: 'Dairy', price: 55, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Amul_Salted_Butter.png', calories: 717, proteinG: 0.8, carbsG: 0.1, fatsG: 81, mealSection: 'Breakfast', dietGoals: ['keto', 'balanced']),
      Product(id: 'p20', name: 'Fresh Malai Paneer 200g', category: 'Dairy', price: 90, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Fresh_Malai_Paneer_200g.png', calories: 265, proteinG: 18, carbsG: 3, fatsG: 20, mealSection: 'Dinner', dietGoals: ['high-protein', 'keto', 'balanced', 'weight-loss']),
      Product(id: 'p21', name: 'Brown Eggs (6 Pack)', category: 'Dairy', price: 60, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Brown_Eggs_6_Pack.png', calories: 70, proteinG: 6, carbsG: 0.5, fatsG: 5, mealSection: 'Breakfast', dietGoals: ['high-protein', 'keto', 'balanced', 'weight-loss']),
      Product(id: 'p22', name: 'Greek Plain Yogurt', category: 'Dairy', price: 80, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Greek_Plain_Yogurt.png', calories: 100, proteinG: 10, carbsG: 4, fatsG: 5, mealSection: 'Breakfast', dietGoals: ['high-protein', 'keto', 'weight-loss', 'balanced']),
      
      // 🍞 Bakery & Grains
      Product(id: 'p23', name: '100% Multigrain Bread', category: 'Bakery', price: 60, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/100_Multigrain_Bread.png', calories: 250, proteinG: 13, carbsG: 41, fatsG: 4.2, mealSection: 'Breakfast', dietGoals: ['vegan', 'high-protein', 'balanced', 'weight-loss']),
      Product(id: 'p24', name: 'Tata Sampann Toor Dal 1kg', category: 'Grains', price: 160, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Tata_Sampann_Toor_Dal_1kg.png', calories: 343, proteinG: 22, carbsG: 62, fatsG: 1.7, mealSection: 'Lunch', dietGoals: ['vegan', 'high-protein', 'balanced']),
      Product(id: 'p25', name: 'India Gate Basmati Rice 1kg', category: 'Grains', price: 120, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/India_Gate_Basmati_Rice_1kg.png', calories: 350, proteinG: 7.1, carbsG: 78, fatsG: 0.6, mealSection: 'Lunch', dietGoals: ['vegan', 'balanced']),
      Product(id: 'p26', name: 'Rolled Oats 1kg', category: 'Grains', price: 180, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Rolled_Oats_1kg.png', calories: 389, proteinG: 16.9, carbsG: 66, fatsG: 6.9, mealSection: 'Breakfast', dietGoals: ['vegan', 'high-protein', 'weight-loss', 'balanced']),
      Product(id: 'p27', name: 'Quinoa 500g', category: 'Grains', price: 320, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Quinoa_500g.png', calories: 368, proteinG: 14.1, carbsG: 64, fatsG: 6.1, mealSection: 'Dinner', dietGoals: ['vegan', 'high-protein', 'weight-loss', 'balanced']),
      
      // 🫒 Snacks & Beverages (Cookies and all at the bottom)
      Product(id: 'p28', name: 'Roasted Salted Almonds 200g', category: 'Snacks', price: 220, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Roasted_Salted_Almonds_200g.png', calories: 579, proteinG: 21, carbsG: 22, fatsG: 50, mealSection: 'Snacks', dietGoals: ['vegan', 'keto', 'high-protein', 'balanced']),
      Product(id: 'p29', name: 'Organic Green Tea 25 Bags', category: 'Beverages', price: 180, imageUrl: 'https://smart-grocery-ai-beige.vercel.app/images/products/Organic_Green_Tea_25_Bags.png', calories: 2, proteinG: 0, carbsG: 0.5, fatsG: 0, mealSection: 'Snacks', dietGoals: ['vegan', 'weight-loss', 'balanced', 'keto']),
    ];
  }
}
