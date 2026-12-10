import 'package:smart_grocery_ai/core/utils/constants.dart';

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
  String get resolvedImageUrl => resolveProductImage(imageUrl, name);
  String get description => '';

  static String _normalizeKey(String input) =>
      input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static const Map<String, String> _exactImageFiles = {
    'apple': 'Apple.png',
    'reddeliciousapple': 'Red_Delicious_Apple.png',
    'banana': 'Banana.png',
    'bananas1kg': 'Fresh_Robusta_Banana.png',
    'freshrobustabanana': 'Fresh_Robusta_Banana.png',
    'mango': 'Mango.png',
    'alphonsomango': 'Alphonso_Mango.png',
    'orange': 'Nagpur_Oranges.png',
    'nagpuroranges': 'Nagpur_Oranges.png',
    'grapes': 'Grapes.png',
    'blackseedlessgrapes': 'Black_Seedless_Grapes.png',
    'strawberry': 'Strawberry.png',
    'freshstrawberries': 'Fresh_Strawberries.png',
    'freshorganicstrawberries': 'Fresh_Strawberries.png',
    'watermelon': 'Watermelon.png',
    'sweetwatermelon': 'Sweet_Watermelon.png',
    'pineapple': 'Pineapple.png',
    'papaya': 'Papaya.png',
    'pomegranate': 'Pomegranate.png',
    'tomato': 'Fresh_Hybrid_Tomato.png',
    'tomatoes1kg': '08_fresh_hybrid_tomato.png',
    'freshhybridtomato': 'Fresh_Hybrid_Tomato.png',
    'potato': 'New_Crop_Potato.png',
    'newcroppotato': 'New_Crop_Potato.png',
    'onion': 'Red_Onion.png',
    'redonion': 'Red_Onion.png',
    'carrot': 'Organic_Carrot.png',
    'organiccarrot': 'Organic_Carrot.png',
    'spinach': 'Fresh_Spinach_Bunch.png',
    'spinach500g': 'Fresh_Spinach_Bunch.png',
    'freshspinachbunch': 'Fresh_Spinach_Bunch.png',
    'broccoli': 'Green_Broccoli.png',
    'greenbroccoli': 'Green_Broccoli.png',
    'cucumber': 'Fresh_Cucumber.png',
    'freshcucumber': 'Fresh_Cucumber.png',
    'cabbage': 'Cabbage.png',
    'capsicum': 'Capsicum.png',
    'freshredbellpeppers': 'Capsicum.png',
    'cauliflower': 'Cauliflower.png',
    'fullcreammilk': 'Full_Cream_Milk_1L.png',
    'fullcreammilk1l': 'Full_Cream_Milk_1L.png',
    'tonedmilk': 'Toned_Milk.png',
    'organicmilk1l': 'Toned_Milk.png',
    'amulsaltedbutter': 'Amul_Salted_Butter.png',
    'saltedbutter': 'Salted_Butter.png',
    'amulprocessedcheeseslices': 'Amul_Processed_Cheese_Slices.png',
    'cheddarcheese': 'Cheddar_Cheese.png',
    'mozzarellacheese': 'Mozzarella_Cheese.png',
    'freshmalaipaneer200g': 'Fresh_Malai_Paneer_200g.png',
    'paneer200g': 'Paneer_200g.png',
    'freshcurd': 'Fresh_Curd.png',
    'greekplainyogurt': 'Greek_Plain_Yogurt.png',
    'greekyogurt': 'Greek_Yogurt.png',
    'greekyogurt400g': 'Greek_Plain_Yogurt.png',
    'browneggs6pack': 'Brown_Eggs_6_Pack.png',
    'eggs12pack': 'Brown_Eggs_6_Pack.png',
    'classicwhitebread': 'Classic_White_Bread.png',
    'whitebread': 'White_Bread.png',
    'healthybrownbread': 'Healthy_Brown_Bread.png',
    'brownbread': 'Brown_Bread.png',
    'wholewheatbread': 'Healthy_Brown_Bread.png',
    '100multigrainbread': '100_Multigrain_Bread.png',
    'multigrainbread': 'Multigrain_Bread.png',
    'frenchbuttercroissant': 'Butter_Croissant.png',
    'buttercroissant': 'Butter_Croissant.png',
    'richchocolatemuffin': 'Chocolate_Muffin.png',
    'chocolatemuffin': 'Chocolate_Muffin.png',
    'blueberrymuffin': 'Blueberry_Muffin.png',
    'burgerbuns4pcs': 'Burger_Buns_4_Pcs.png',
    'chocochipcookies': 'Choco_Chip_Cookies.png',
    'oatmealcookies': 'Oatmeal_Cookies.png',
    'fruitcake': 'Fruit_Cake.png',
    'freshchickenbreast500g': 'Fresh_Chicken_Breast_500g.png',
    'chickenbreast500g': 'Fresh_Chicken_Breast_500g.png',
    'chickencurrycut1kg': 'Chicken_Curry_Cut_1kg.png',
    'chickendrumsticks': 'Chicken_Drumsticks.png',
    'freshmuttonkeema500g': 'Fresh_Mutton_Keema_500g.png',
    'muttonkeema500g': 'Fresh_Mutton_Keema_500g.png',
    'muttoncurrycut1kg': 'Mutton_Curry_Cut_1kg.png',
    'freshrohufish1kg': 'Fresh_Rohu_Fish_1kg.png',
    'rohufish1kg': 'Fresh_Rohu_Fish_1kg.png',
    'prawns500g': 'Prawns_500g.png',
    'salmonfillet': 'Salmon_Fillet.png',
    'fortunesunfloweroil1l': 'Fortune_Sunflower_Oil_1L.png',
    'sunfloweroil1l': 'Sunflower_Oil_1L.png',
    'borgesextravirginoliveoil500ml': 'Borges_Extra_Virgin_Olive_Oil_500ml.png',
    'extravirginoliveoil500ml': 'Borges_Extra_Virgin_Olive_Oil_500ml.png',
    'oliveoil500ml': 'Borges_Extra_Virgin_Olive_Oil_500ml.png',
    'daburkachighanimustardoil1l': 'Dabur_Kachi_Ghani_Mustard_Oil_1L.png',
    'mustardoil1l': 'Dabur_Kachi_Ghani_Mustard_Oil_1L.png',
    'parachutepurecoconutoil500ml': 'Parachute_Pure_Coconut_Oil_500ml.png',
    'coconutoil500ml': 'Coconut_Oil_500ml.png',
    'groundnutoil1l': 'Groundnut_Oil_1L.png',
    'sesameoil500ml': 'Sesame_Oil_500ml.png',
    'purecowghee500g': 'Pure_Cow_Ghee_500g.png',
    'purecowghee': 'Pure_Cow_Ghee_500g.png',
    'quinoa500g': 'Quinoa_500g.png',
    'indiagatebasmatirice1kg': 'India_Gate_Basmati_Rice_1kg.png',
    'basmatirice1kg': 'India_Gate_Basmati_Rice_1kg.png',
    'brownrice1kg': 'Quinoa_500g.png',
    'sonamasooririce5kg': 'Sona_Masoori_Rice_5kg.png',
    'aashirvaadshudhchakkiatta5kg': 'Aashirvaad_Shudh_Chakki_Atta_5kg.png',
    'wholewheatatta5kg': 'Whole_Wheat_Atta_5kg.png',
    'tatasampanntoordal1kg': 'Tata_Sampann_Toor_Dal_1kg.png',
    'toordal1kg': 'Toor_Dal_1kg.png',
    'moongdal1kg': 'Moong_Dal_1kg.png',
    'chanadal1kg': 'Chana_Dal_1kg.png',
    'rolledoats1kg': 'Rolled_Oats_1kg.png',
    'tropicana100orangejuice1l': 'Tropicana_100_Orange_Juice_1L.png',
    'nescafecoldcoffee250ml': 'Nescafe_Cold_Coffee_250ml.png',
    'tatateagold500g': 'Tata_Tea_Gold_500g.png',
    'redbullenergydrink250ml': 'Red_Bull_Energy_Drink_250ml.png',
    'cocacolaoriginal750ml': 'Coca_Cola_Original_750ml.png',
    'organicgreentea25bags': 'Organic_Green_Tea_25_Bags.png',
    'kurkuremasalamunch': 'Kurkure_Masala_Munch.png',
    'kurkuregreenchutneystyle': 'Kurkure_Green_Chutney_Style.png',
    'laysclassicsaltedchips': 'Lays_Classic_Salted_Chips.png',
    'laysindiamagicmasala': 'Lays_India_Magic_Masala.png',
    'laysamericanstylecreamonion': 'Lays_American_Style_Cream_Onion.png',
    'laysspanishtomatotango': 'Lays_Spanish_Tomato_Tango.png',
    'oreochocolatecreambiscuits': 'Oreo_Chocolate_Cream_Biscuits.png',
    'britanniajimjambiscuits': 'Britannia_JimJam_Biscuits.png',
    'parleggoldbiscuits': 'Parle_G_Gold_Biscuits.png',
    'britanniagooddaybuttercookies': 'Britannia_Good_Day_Butter_Cookies.png',
    'sunfeastdarkfantasychocofills': 'Sunfeast_Dark_Fantasy_Choco_Fills.png',
    'bingomadanglesveryperiperi': 'Bingo_Mad_Angles_Very_Peri_Peri.png',
    'doritosnachocheesetortillachips': 'Doritos_Nacho_Cheese_Tortilla_Chips.png',
    'pringlessourcreamonion': 'Pringles_Sour_Cream_Onion.png',
    'cheetoscheesepuffs': 'Cheetos_Cheese_Puffs.png',
    'britanniabourbonchocolatebiscuits': 'Britannia_Bourbon_Chocolate_Biscuits.png',
    'parlehideseekchocochip': 'Parle_Hide_Seek_Choco_Chip.png',
    'haldiramaloobhujia200g': 'Haldiram_Aloo_Bhujia_200g.png',
    'haldiramkhattameethamixture': 'Haldiram_Khatta_Meetha_Mixture.png',
    'actiigoldenbutterpopcorn': 'Act_II_Golden_Butter_Popcorn.png',
    'snickerspeanutchocolatebar': 'Snickers_Peanut_Chocolate_Bar.png',
    'cadburydairymilksilkchocolate': 'Cadbury_Dairy_Milk_Silk_Chocolate.png',
    'kitkat4fingerchocolatewafers': 'KitKat_4_Finger_Chocolate_Wafers.png',
    'roastedsaltedalmonds200g': 'Roasted_Salted_Almonds_200g.png',
    'premiumwholecashews200g': 'Premium_Whole_Cashews_200g.png',
  };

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
    final key = _normalizeKey(productName);
    final exactFile = _exactImageFiles[key];
    if (exactFile != null) {
      return '${AppConstants.imageBaseUrl}/$exactFile';
    }

    if (rawUrl.startsWith('/images/products/')) {
      return '${AppConstants.baseUrl}$rawUrl';
    }

    if (rawUrl.startsWith('http') &&
        !rawUrl.contains('via.placeholder') &&
        !rawUrl.contains('placehold') &&
        !rawUrl.contains('loremflickr')) {
      return rawUrl;
    }

    return '${AppConstants.imageBaseUrl}/Red_Delicious_Apple.png';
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
    Category(id: 'Vegetables', name: 'Vegetables', emoji: '??', colorHex: '#059669'),
    Category(id: 'Fruits', name: 'Fruits', emoji: '??', colorHex: '#EA580C'),
    Category(id: 'Dairy', name: 'Dairy', emoji: '??', colorHex: '#4F46E5'),
    Category(id: 'Bakery', name: 'Bakery', emoji: '??', colorHex: '#D97706'),
    Category(id: 'Meat', name: 'Meat & Fish', emoji: '??', colorHex: '#DC2626'),
    Category(id: 'Snacks', name: 'Snacks', emoji: '??', colorHex: '#7C3AED'),
    Category(id: 'Beverages', name: 'Beverages', emoji: '?', colorHex: '#0891B2'),
    Category(id: 'Grains', name: 'Grains', emoji: '??', colorHex: '#CA8A04'),
  ];
}
