import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_grocery_ai/core/models/product.dart';
import 'package:smart_grocery_ai/core/services/api_service.dart';
import 'package:smart_grocery_ai/core/providers/diet_provider.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';

class SmartPlannerScreen extends StatefulWidget {
  final VoidCallback onBack;

  const SmartPlannerScreen({super.key, required this.onBack});

  @override
  State<SmartPlannerScreen> createState() => _SmartPlannerScreenState();
}

class _SmartPlannerScreenState extends State<SmartPlannerScreen> {
  List<Product> _allProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final list = await ApiService.fetchProducts();
    if (mounted) {
      setState(() {
        _allProducts = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dietProvider = Provider.of<DietProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final goalMeta = dietProvider.currentGoalMeta;
    final allocatedMeals = dietProvider.getAllocatedMeals(_allProducts);

    double totalCost = 0;
    allocatedMeals.forEach((sec, items) {
      for (var p in items) {
        totalCost += p.price;
      }
    });

    final bool overBudget = totalCost > dietProvider.weeklyBudget;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // Header Banner Sliver
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFDB2777)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        onPressed: widget.onBack,
                      ),
                      const Expanded(
                        child: Text(
                          'AI Smart Diet Allocator',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Goal Icon Circle
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white30),
                    ),
                    alignment: Alignment.center,
                    child: Text(goalMeta.icon, style: const TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Personalized for ${dietProvider.familySize} Person • ${goalMeta.label.toUpperCase()}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // 5 Goal Selector Buttons Bar
                  SizedBox(
                    height: 42,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: dietProvider.goals.length,
                      itemBuilder: (context, index) {
                        final g = dietProvider.goals[index];
                        final isSelected = dietProvider.activeGoal == g.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: InkWell(
                            onTap: () {
                              dietProvider.setActiveGoal(g.id);
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected ? Colors.white : Colors.white24,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Row(
                                children: [
                                  Text(g.icon, style: const TextStyle(fontSize: 16)),
                                  const SizedBox(width: 6),
                                  Text(
                                    g.label,
                                    style: TextStyle(
                                      color: isSelected ? const Color(0xFF312E81) : Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Active Goal Title Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${goalMeta.icon} ${goalMeta.title}',
                          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          goalMeta.desc,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Budget Alert Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: overBudget ? Colors.red.shade50 : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: overBudget ? Colors.red.shade100 : const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          overBudget ? Icons.error_outline_rounded : Icons.trending_down_rounded,
                          color: overBudget ? Colors.red : const Color(0xFF059669),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Estimate: ₹${totalCost.toInt()}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  color: overBudget ? Colors.red.shade900 : const Color(0xFF065F46),
                                ),
                              ),
                              Text(
                                overBudget
                                    ? 'Exceeds weekly limit of ₹${dietProvider.weeklyBudget.toInt()}'
                                    : 'Fits comfortably inside weekly allowance of ₹${dietProvider.weeklyBudget.toInt()}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: overBudget ? Colors.red.shade700 : const Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Macro Allocation Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Target Weekly Macro Allocation',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Text('${goalMeta.macros['p']}%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.blue.shade700)),
                                    const Text('PROTEIN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Text('${goalMeta.macros['c']}%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.amber.shade800)),
                                    const Text('CARBS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.amber)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.pink.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Text('${goalMeta.macros['f']}%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.pink.shade700)),
                                    const Text('HEALTHY FATS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.pink)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 4 ALLOCATED MEAL SECTIONS
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator(color: Color(0xFF4F46E5)))
                  else
                    Column(
                      children: allocatedMeals.entries.map((entry) {
                        final secTitle = entry.key;
                        final items = entry.value;
                        if (items.isEmpty) return const SizedBox.shrink();

                        String secHeader = '🌅 Breakfast Essentials';
                        Color secBg = Colors.amber.shade50;
                        Color secText = Colors.amber.shade900;
                        if (secTitle == 'Lunch') {
                          secHeader = '☀️ Lunch & Main Course';
                          secBg = Colors.indigo.shade50;
                          secText = Colors.indigo.shade900;
                        } else if (secTitle == 'Snacks') {
                          secHeader = '🍎 Evening Snacks & Hydration';
                          secBg = Colors.teal.shade50;
                          secText = Colors.teal.shade900;
                        } else if (secTitle == 'Dinner') {
                          secHeader = '🌙 Dinner & Recovery';
                          secBg = Colors.purple.shade50;
                          secText = Colors.purple.shade900;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: secBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  secHeader,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: secText),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Column(
                                children: items.map((p) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.grey.shade100),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF8FAFC),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Image.network(p.imageUrl, fit: BoxFit.contain),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                              Text('₹${p.price.toInt()} • ${p.calories} kcal', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.add_shopping_cart_rounded, color: Color(0xFF4F46E5), size: 20),
                                          onPressed: () {
                                            cartProvider.addToCart(p);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Added ${p.name} to cart!'), duration: const Duration(seconds: 1)),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Add All Bundle Button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AI BASKET TOTAL', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text('₹${totalCost.toInt()}', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF0F172A))),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    allocatedMeals.forEach((sec, items) {
                      for (var p in items) {
                        cartProvider.addToCart(p);
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added complete ${goalMeta.label} Bundle to Cart!'),
                        backgroundColor: const Color(0xFF4F46E5),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text('Add ${goalMeta.label} Bundle', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
