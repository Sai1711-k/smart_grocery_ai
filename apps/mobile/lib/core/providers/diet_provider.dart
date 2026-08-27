import 'package:flutter/foundation.dart';
import 'package:smart_grocery_ai/core/models/product.dart';

class DietGoalMeta {
  final String id;
  final String label;
  final String icon;
  final String title;
  final String desc;
  final Map<String, int> macros; // p, c, f percentages
  final Map<String, String> mealPlan;

  DietGoalMeta({
    required this.id,
    required this.label,
    required this.icon,
    required this.title,
    required this.desc,
    required this.macros,
    required this.mealPlan,
  });
}

class DietProvider extends ChangeNotifier {
  String _activeGoal = 'balanced';
  int _familySize = 1;
  double _monthlyBudget = 15000;

  String get activeGoal => _activeGoal;
  int get familySize => _familySize;
  double get weeklyBudget => _monthlyBudget / 4;

  final List<DietGoalMeta> goals = [
    DietGoalMeta(
      id: 'balanced',
      label: 'Balanced',
      icon: '🎯',
      title: 'Balanced Energy & Wellness Plan',
      desc: 'Optimal daily energy, essential vitamins, and wholesome nutrition allocated across 4 meals for the entire family.',
      macros: {'p': 45, 'c': 30, 'f': 25},
      mealPlan: {
        'breakfast': '100% Multigrain Bread Toast + Full Cream Milk / Tea',
        'lunch': 'India Gate Basmati Rice + Tata Sampann Toor Dal + Fresh Spinach',
        'snack': 'Fresh Robusta Banana or Red Delicious Apple',
        'dinner': 'Fresh Malai Paneer Curry + Wheat Chapati / Rice',
      },
    ),
    DietGoalMeta(
      id: 'high-protein',
      label: 'High Protein',
      icon: '💪',
      title: 'Muscle Growth & Active Recovery Plan',
      desc: 'Maximum protein density allocated across 4 meals to support lean muscle gain, strength workouts, and fast recovery.',
      macros: {'p': 60, 'c': 20, 'f': 20},
      mealPlan: {
        'breakfast': '4 Boiled Brown Eggs + Greek Plain Yogurt',
        'lunch': '250g Fresh Chicken Breast / Rohu Fish + Quinoa Bowl',
        'snack': 'Roasted Salted Almonds + Paneer Slices',
        'dinner': 'Fresh Mutton Keema / Paneer Sautéed with Spinach',
      },
    ),
    DietGoalMeta(
      id: 'keto',
      label: 'Keto / Low Carb',
      icon: '🥑',
      title: 'Ketogenic Fat Burning Plan',
      desc: 'Ultra-low carb and high healthy fat intake allocated across 4 meals to stimulate body fat burning and steady mental energy.',
      macros: {'p': 25, 'c': 5, 'f': 70},
      mealPlan: {
        'breakfast': 'Brown Eggs Scrambled in Amul Salted Butter & Cheese',
        'lunch': 'Fresh Chicken Breast / Malai Paneer Sautéed in Pure Cow Ghee',
        'snack': 'Mozzarella Cheese Slices + Premium Whole Cashews',
        'dinner': 'Pan-Seared Rohu Fish / Paneer with Broccoli in Olive Oil',
      },
    ),
    DietGoalMeta(
      id: 'vegan',
      label: '100% Plant Vegan',
      icon: '🌱',
      title: 'Ethical Plant Power & High Fiber Plan',
      desc: 'Pure 100% plant-based nutrients allocated across 4 meals packed with natural antioxidant-rich fruits, greens, and grains.',
      macros: {'p': 35, 'c': 45, 'f': 20},
      mealPlan: {
        'breakfast': 'Rolled Oats Porridge with Alphonso Mango & Bananas',
        'lunch': 'Moong Dal / Toor Dal + Basmati Rice + Organic Carrots',
        'snack': 'Organic Green Tea + Roasted Almonds',
        'dinner': 'Steamed Broccoli & Spinach Quinoa Bowl in Sunflower Oil',
      },
    ),
    DietGoalMeta(
      id: 'weight-loss',
      label: 'Weight Loss',
      icon: '🔥',
      title: 'Caloric Deficit & High Satiety Plan',
      desc: 'High-volume, nutrient-dense foods allocated across 4 meals engineered to keep you full while burning body fat.',
      macros: {'p': 50, 'c': 25, 'f': 25},
      mealPlan: {
        'breakfast': 'Organic Green Tea + 2 Boiled Eggs / Rolled Oats',
        'lunch': 'Grilled Chicken Breast / Tofu + Green Broccoli & Cucumber Salad',
        'snack': 'Sweet Watermelon Slice or Red Apple',
        'dinner': 'Light Moong Dal Soup + Fresh Spinach Sauté',
      },
    ),
  ];

  DietGoalMeta get currentGoalMeta {
    return goals.firstWhere((g) => g.id == _activeGoal, orElse: () => goals[0]);
  }

  void setActiveGoal(String goalId) {
    _activeGoal = goalId;
    notifyListeners();
  }

  void setFamilySize(int size) {
    _familySize = size;
    notifyListeners();
  }

  // Filter products by active diet goal and group by 4 meal sections
  Map<String, List<Product>> getAllocatedMeals(List<Product> allProducts) {
    final filtered = allProducts.where((p) {
      if (_activeGoal == 'balanced') return p.dietGoals.contains('balanced');
      return p.dietGoals.contains(_activeGoal);
    }).toList();

    final Map<String, List<Product>> grouped = {
      'Breakfast': [],
      'Lunch': [],
      'Snacks': [],
      'Dinner': [],
    };

    for (var item in filtered) {
      if (grouped.containsKey(item.mealSection)) {
        grouped[item.mealSection]!.add(item);
      } else {
        grouped['Lunch']!.add(item);
      }
    }

    return grouped;
  }
}
