/// A single item in the AI Smart Diet Bundle (Smart Planner screen).
/// Mirrors the INITIAL_CATALOG structure from smart-planner.tsx.
class DietItem {
  final String id;
  final String name;
  final double price;
  final String category;
  final List<String> dietTags; // 'veg','vegan','high-protein','keto','balanced','weight-loss'
  final int baseQty;
  int recommendedQty;
  final double cals;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final String emoji;
  final String imageUrl;

  DietItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.dietTags,
    required this.baseQty,
    required this.recommendedQty,
    required this.cals,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.emoji,
    required this.imageUrl,
  });

  DietItem copyWith({int? recommendedQty}) => DietItem(
        id: id,
        name: name,
        price: price,
        category: category,
        dietTags: dietTags,
        baseQty: baseQty,
        recommendedQty: recommendedQty ?? this.recommendedQty,
        cals: cals,
        proteinG: proteinG,
        carbsG: carbsG,
        fatsG: fatsG,
        emoji: emoji,
        imageUrl: imageUrl,
      );

  double get lineTotal => price * recommendedQty;
}

/// The 5 diet goals from smart-planner.tsx
class DietGoal {
  final String id;
  final String label;
  final String emoji;
  final String description;
  final Map<String, int> macros; // {p, c, f} percentages

  const DietGoal({
    required this.id,
    required this.label,
    required this.emoji,
    required this.description,
    required this.macros,
  });

  static const List<DietGoal> all = [
    DietGoal(
      id: 'balanced',
      label: 'Balanced',
      emoji: '🎯',
      description: 'Optimal daily energy & overall health',
      macros: {'p': 45, 'c': 30, 'f': 25},
    ),
    DietGoal(
      id: 'high-protein',
      label: 'High Protein',
      emoji: '💪',
      description: 'Lean muscle growth & active recovery',
      macros: {'p': 60, 'c': 20, 'f': 20},
    ),
    DietGoal(
      id: 'keto',
      label: 'Keto / Low Carb',
      emoji: '🥑',
      description: 'Healthy fats & minimal carb intake',
      macros: {'p': 25, 'c': 5, 'f': 70},
    ),
    DietGoal(
      id: 'vegan',
      label: '100% Plant Vegan',
      emoji: '🌱',
      description: 'Ethical, fiber-rich plant nutrition',
      macros: {'p': 35, 'c': 45, 'f': 20},
    ),
    DietGoal(
      id: 'weight-loss',
      label: 'Weight Loss',
      emoji: '🔥',
      description: 'Caloric deficit & high satiety',
      macros: {'p': 50, 'c': 25, 'f': 25},
    ),
  ];
}

/// The 15-item local AI catalog — mirrors INITIAL_CATALOG in smart-planner.tsx
class AiCatalog {
  static List<DietItem> get all => [
    DietItem(id:'ai1',  name:'Fresh Malai Paneer 200g',      price:90,  category:'Dairy',      dietTags:['veg','high-protein','keto','balanced','weight-loss'],       baseQty:2, recommendedQty:2, cals:265,  proteinG:18,   carbsG:3,   fatsG:20,  emoji:'🧀', imageUrl:'/images/products/Fresh_Malai_Paneer_200g.png'),
    DietItem(id:'ai2',  name:'Brown Eggs (6 Pack)',           price:60,  category:'Dairy',      dietTags:['high-protein','keto','balanced','weight-loss'],              baseQty:2, recommendedQty:2, cals:70,   proteinG:6,    carbsG:0.5, fatsG:5,   emoji:'🥚', imageUrl:'/images/products/Brown_Eggs_6_Pack.png'),
    DietItem(id:'ai3',  name:'Fresh Spinach Bunch',           price:20,  category:'Vegetables', dietTags:['veg','vegan','keto','high-protein','balanced','weight-loss'],baseQty:3, recommendedQty:3, cals:23,   proteinG:2.9,  carbsG:3.6, fatsG:0.4, emoji:'🥬', imageUrl:'/images/products/Fresh_Spinach_Bunch.png'),
    DietItem(id:'ai4',  name:'Alphonso Mango',                price:200, category:'Fruits',     dietTags:['veg','vegan','balanced'],                                    baseQty:2, recommendedQty:2, cals:135,  proteinG:1.1,  carbsG:35,  fatsG:0.6, emoji:'🥭', imageUrl:'/images/products/Alphonso_Mango.png'),
    DietItem(id:'ai5',  name:'Tata Sampann Toor Dal 1kg',     price:160, category:'Grains',     dietTags:['veg','vegan','high-protein','balanced'],                     baseQty:1, recommendedQty:1, cals:343,  proteinG:22,   carbsG:62,  fatsG:1.7, emoji:'🥣', imageUrl:'/images/products/Tata_Sampann_Toor_Dal_1kg.png'),
    DietItem(id:'ai6',  name:'India Gate Basmati Rice 1kg',   price:120, category:'Grains',     dietTags:['veg','vegan','balanced'],                                    baseQty:2, recommendedQty:2, cals:350,  proteinG:7.1,  carbsG:78,  fatsG:0.6, emoji:'🍚', imageUrl:'/images/products/India_Gate_Basmati_Rice_1kg.png'),
    DietItem(id:'ai7',  name:'Full Cream Milk 1L',            price:66,  category:'Dairy',      dietTags:['veg','high-protein','balanced'],                             baseQty:3, recommendedQty:3, cals:620,  proteinG:32,   carbsG:48,  fatsG:35,  emoji:'🥛', imageUrl:'/images/products/Full_Cream_Milk_1L.png'),
    DietItem(id:'ai8',  name:'Fresh Chicken Breast 500g',     price:280, category:'Meat',       dietTags:['high-protein','keto','weight-loss','balanced'],              baseQty:1, recommendedQty:1, cals:165,  proteinG:31,   carbsG:0,   fatsG:3.6, emoji:'🥩', imageUrl:'/images/products/Fresh_Chicken_Breast_500g.png'),
    DietItem(id:'ai9',  name:'Classic White Bread',           price:40,  category:'Bakery',     dietTags:['veg','balanced'],                                            baseQty:2, recommendedQty:2, cals:265,  proteinG:9,    carbsG:49,  fatsG:3.2, emoji:'🍞', imageUrl:'/images/products/Classic_White_Bread.png'),
    DietItem(id:'ai10', name:'Red Delicious Apple',           price:150, category:'Fruits',     dietTags:['veg','vegan','balanced','weight-loss'],                      baseQty:1, recommendedQty:1, cals:95,   proteinG:0.5,  carbsG:25,  fatsG:0.3, emoji:'🍎', imageUrl:'/images/products/Red_Delicious_Apple.png'),
    DietItem(id:'ai11', name:'Fortune Sunflower Oil 1L',      price:140, category:'Oils',       dietTags:['veg','vegan','keto','balanced'],                             baseQty:1, recommendedQty:1, cals:884,  proteinG:0,    carbsG:0,   fatsG:100, emoji:'🫒', imageUrl:'/images/products/Fortune_Sunflower_Oil_1L.png'),
    DietItem(id:'ai12', name:'100% Multigrain Bread',         price:60,  category:'Bakery',     dietTags:['veg','vegan','high-protein','balanced','weight-loss'],       baseQty:2, recommendedQty:2, cals:250,  proteinG:13,   carbsG:41,  fatsG:4.2, emoji:'🍞', imageUrl:'/images/products/100_Multigrain_Bread.png'),
    DietItem(id:'ai13', name:'Rolled Oats 1kg',               price:180, category:'Grains',     dietTags:['veg','vegan','high-protein','weight-loss','balanced'],       baseQty:1, recommendedQty:1, cals:389,  proteinG:16.9, carbsG:66,  fatsG:6.9, emoji:'🥣', imageUrl:'/images/products/Rolled_Oats_1kg.png'),
    DietItem(id:'ai14', name:'Greek Plain Yogurt',            price:80,  category:'Dairy',      dietTags:['veg','high-protein','keto','weight-loss','balanced'],        baseQty:2, recommendedQty:2, cals:100,  proteinG:10,   carbsG:4,   fatsG:5,   emoji:'🥣', imageUrl:'/images/products/Greek_Plain_Yogurt.png'),
    DietItem(id:'ai15', name:'Roasted Salted Almonds 200g',   price:220, category:'Snacks',     dietTags:['veg','vegan','keto','high-protein','balanced'],              baseQty:1, recommendedQty:1, cals:579,  proteinG:21,   carbsG:22,  fatsG:50,  emoji:'🥜', imageUrl:'/images/products/Roasted_Salted_Almonds_200g.png'),
  ];
}
