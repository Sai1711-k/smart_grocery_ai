import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';
import 'api_service.dart';

class ProductService {
  ProductService._();
  static final ProductService instance = ProductService._();

  /// Fetches products from the Next.js /api/products route on Vercel.
  /// This endpoint returns from Supabase or falls back to the ~100-product
  /// hardcoded catalog — so it always returns data.
  Future<ApiResult<List<Product>>> fetchProducts() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/api/products');
      final res = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(AppConstants.requestTimeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        if (json['success'] == true) {
          final list = (json['data'] as List<dynamic>)
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList();
          return ApiResult.ok(list);
        }
        return ApiResult.err(json['error'] as String? ?? 'Failed to load products');
      }
      return ApiResult.err('HTTP ${res.statusCode}');
    } catch (e) {
      // Return the hardcoded fallback catalog so the app works offline
      return ApiResult.ok(_fallbackCatalog);
    }
  }

  /// Filter products by category — mirrors the web app's filtering logic
  List<Product> filterByCategory(List<Product> products, String category) {
    final cat = category.toLowerCase();
    return products.where((p) {
      final pCat = p.category.toLowerCase();
      final pName = p.name.toLowerCase();

      if (cat == 'top deals') return p.price < 100 || p.healthScore > 90;
      if (cat == 'for you') return p.healthScore >= 80;
      if (cat.contains('beverag')) {
        return pCat.contains('beverag') ||
            pName.contains('juice') ||
            pName.contains('coffee') ||
            pName.contains('tea') ||
            pName.contains('cola');
      }
      if (cat.contains('oil')) {
        return pCat.contains('oil') || pName.contains('oil') || pName.contains('ghee');
      }
      if (cat.contains('snack')) {
        return pCat.contains('snack') ||
            pName.contains('biscuit') ||
            pName.contains('chips') ||
            pName.contains('kurkure') ||
            pName.contains('lays') ||
            pName.contains('oreo') ||
            pName.contains('cookie');
      }
      if (cat.contains('grain') || cat.contains('rice')) {
        return pCat.contains('grain') ||
            pName.contains('rice') ||
            pName.contains('atta') ||
            pName.contains('dal') ||
            pName.contains('oat');
      }
      if (cat.contains('meat') || cat.contains('non-veg')) {
        return pCat.contains('meat') ||
            pName.contains('chicken') ||
            pName.contains('mutton') ||
            pName.contains('fish');
      }
      return pCat.contains(cat) || cat.contains(pCat);
    }).toList();
  }

  List<Product> search(List<Product> products, String query) {
    if (query.isEmpty) return products;
    final q = query.toLowerCase();
    return products
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q))
        .toList();
  }

  // ─── Hardcoded fallback catalog ───────────────────────────────────────────
  // A representative subset that mirrors the web fallback
  static final List<Product> _fallbackCatalog = [
    // Fruits
    Product(id:'f1', name:'Red Delicious Apple',     category:'Fruits',     price:150, imageUrl:'/images/products/Red_Delicious_Apple.png',          stockQuantity:50),
    Product(id:'f2', name:'Fresh Robusta Banana',    category:'Fruits',     price:60,  imageUrl:'/images/products/Fresh_Robusta_Banana.png',         stockQuantity:80),
    Product(id:'f3', name:'Alphonso Mango',          category:'Fruits',     price:200, imageUrl:'/images/products/Alphonso_Mango.png',               stockQuantity:30),
    Product(id:'f4', name:'Nagpur Oranges',          category:'Fruits',     price:120, imageUrl:'/images/products/Nagpur_Oranges.png',               stockQuantity:45),
    Product(id:'f5', name:'Fresh Strawberries',      category:'Fruits',     price:250, imageUrl:'/images/products/Fresh_Strawberries.png',           stockQuantity:20),
    // Vegetables
    Product(id:'v1', name:'Fresh Hybrid Tomato',     category:'Vegetables', price:40,  imageUrl:'/images/products/Fresh_Hybrid_Tomato.png',          stockQuantity:100),
    Product(id:'v2', name:'New Crop Potato',         category:'Vegetables', price:30,  imageUrl:'/images/products/New_Crop_Potato.png',              stockQuantity:100),
    Product(id:'v3', name:'Red Onion',               category:'Vegetables', price:35,  imageUrl:'/images/products/Red_Onion.png',                    stockQuantity:100),
    Product(id:'v4', name:'Organic Carrot',          category:'Vegetables', price:50,  imageUrl:'/images/products/Organic_Carrot.png',               stockQuantity:60),
    Product(id:'v5', name:'Fresh Spinach Bunch',     category:'Vegetables', price:20,  imageUrl:'/images/products/Fresh_Spinach_Bunch.png',          stockQuantity:40),
    Product(id:'v6', name:'Green Broccoli',          category:'Vegetables', price:150, imageUrl:'/images/products/Green_Broccoli.png',               stockQuantity:25),
    // Dairy
    Product(id:'d1', name:'Full Cream Milk 1L',      category:'Dairy',      price:66,  imageUrl:'/images/products/Full_Cream_Milk_1L.png',           stockQuantity:200),
    Product(id:'d2', name:'Fresh Malai Paneer 200g', category:'Dairy',      price:90,  imageUrl:'/images/products/Fresh_Malai_Paneer_200g.png',      stockQuantity:80),
    Product(id:'d3', name:'Brown Eggs (6 Pack)',     category:'Dairy',      price:60,  imageUrl:'/images/products/Brown_Eggs_6_Pack.png',            stockQuantity:120),
    Product(id:'d4', name:'Greek Plain Yogurt',      category:'Dairy',      price:80,  imageUrl:'/images/products/Greek_Plain_Yogurt.png',           stockQuantity:60),
    Product(id:'d5', name:'Amul Salted Butter',      category:'Dairy',      price:55,  imageUrl:'/images/products/Amul_Salted_Butter.png',          stockQuantity:90),
    // Bakery
    Product(id:'b1', name:'Classic White Bread',     category:'Bakery',     price:40,  imageUrl:'/images/products/Classic_White_Bread.png',          stockQuantity:70),
    Product(id:'b2', name:'100% Multigrain Bread',   category:'Bakery',     price:60,  imageUrl:'/images/products/100_Multigrain_Bread.png',         stockQuantity:50),
    Product(id:'b3', name:'French Butter Croissant', category:'Bakery',     price:80,  imageUrl:'/images/products/Butter_Croissant.png',             stockQuantity:30),
    Product(id:'b4', name:'Choco Chip Cookies',      category:'Bakery',     price:50,  imageUrl:'/images/products/Choco_Chip_Cookies.png',           stockQuantity:60),
    // Meat
    Product(id:'m1', name:'Fresh Chicken Breast 500g', category:'Meat',     price:280, imageUrl:'/images/products/Fresh_Chicken_Breast_500g.png',   stockQuantity:40),
    Product(id:'m2', name:'Chicken Curry Cut 1kg',   category:'Meat',       price:450, imageUrl:'/images/products/Chicken_Curry_Cut_1kg.png',        stockQuantity:30),
    Product(id:'m3', name:'Fresh Rohu Fish 1kg',     category:'Meat',       price:300, imageUrl:'/images/products/Fresh_Rohu_Fish_1kg.png',          stockQuantity:20),
    // Oils
    Product(id:'o1', name:'Fortune Sunflower Oil 1L',category:'Oils',       price:140, imageUrl:'/images/products/Fortune_Sunflower_Oil_1L.png',     stockQuantity:80),
    Product(id:'o2', name:'Pure Cow Ghee 500g',      category:'Oils',       price:350, imageUrl:'/images/products/Pure_Cow_Ghee_500g.png',           stockQuantity:40),
    Product(id:'o3', name:'Borges Extra Virgin Olive Oil 500ml', category:'Oils', price:450, imageUrl:'/images/products/Borges_Extra_Virgin_Olive_Oil_500ml.png', stockQuantity:25),
    // Grains
    Product(id:'g1', name:'India Gate Basmati Rice 1kg', category:'Grains', price:120, imageUrl:'/images/products/India_Gate_Basmati_Rice_1kg.png', stockQuantity:100),
    Product(id:'g2', name:'Aashirvaad Shudh Chakki Atta 5kg', category:'Grains', price:220, imageUrl:'/images/products/Aashirvaad_Shudh_Chakki_Atta_5kg.png', stockQuantity:80),
    Product(id:'g3', name:'Tata Sampann Toor Dal 1kg', category:'Grains',   price:160, imageUrl:'/images/products/Tata_Sampann_Toor_Dal_1kg.png',   stockQuantity:90),
    Product(id:'g4', name:'Rolled Oats 1kg',         category:'Grains',     price:180, imageUrl:'/images/products/Rolled_Oats_1kg.png',              stockQuantity:70),
    // Snacks
    Product(id:'s1', name:'Lays Classic Salted Chips', category:'Snacks',   price:20,  imageUrl:'/images/products/Lays_Classic_Salted_Chips.png',   stockQuantity:200),
    Product(id:'s2', name:'Kurkure Masala Munch',    category:'Snacks',     price:20,  imageUrl:'/images/products/Kurkure_Masala_Munch.png',         stockQuantity:200),
    Product(id:'s3', name:'Oreo Chocolate Cream Biscuits', category:'Snacks', price:40, imageUrl:'/images/products/Oreo_Chocolate_Cream_Biscuits.png', stockQuantity:120),
    Product(id:'s4', name:'Roasted Salted Almonds 200g', category:'Snacks', price:220, imageUrl:'/images/products/Roasted_Salted_Almonds_200g.png', stockQuantity:60),
    // Beverages
    Product(id:'bv1', name:'Tropicana 100% Orange Juice 1L', category:'Beverages', price:130, imageUrl:'/images/products/Tropicana_100_Orange_Juice_1L.png', stockQuantity:80),
    Product(id:'bv2', name:'Nescafe Cold Coffee 250ml', category:'Beverages', price:65, imageUrl:'/images/products/Nescafe_Cold_Coffee_250ml.png',  stockQuantity:100),
    Product(id:'bv3', name:'Tata Tea Gold 500g',     category:'Beverages',  price:280, imageUrl:'/images/products/Tata_Tea_Gold_500g.png',           stockQuantity:90),
    Product(id:'bv4', name:'Coca-Cola Original 750ml', category:'Beverages', price:45, imageUrl:'/images/products/Coca_Cola_Original_750ml.png',    stockQuantity:150),
  ];
}
