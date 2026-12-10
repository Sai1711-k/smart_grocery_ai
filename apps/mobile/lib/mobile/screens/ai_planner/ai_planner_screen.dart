import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/models/diet_item.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';
import 'package:smart_grocery_ai/core/providers/product_provider.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';
import 'package:smart_grocery_ai/core/services/ai_service.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

class AiPlannerScreen extends StatefulWidget {
  const AiPlannerScreen({super.key});

  @override
  State<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends State<AiPlannerScreen> {
  String _activeGoalId = 'balanced';
  String _activeCategory = 'All'; // Added category state
  List<DietItem> _bundle = [];
  bool _adding = false;
  bool _added = false;

  final List<Map<String, String>> _categories = [
    {'label': 'All', 'icon': '🛒'},
    {'label': 'Fruits', 'icon': '🍎'},
    {'label': 'Vegetables', 'icon': '🥦'},
    {'label': 'Dairy', 'icon': '🥛'},
    {'label': 'Meat', 'icon': '🥩'},
    {'label': 'Grains', 'icon': '🌾'},
  ];

  @override
  void initState() {
    super.initState();
    _rebuildBundle();
  }

  bool _generatingAI = false;

  Future<void> _rebuildBundle() async {
    final familySize = context.read<PreferencesProvider>().preferences.familySize;
    final products = context.read<ProductProvider>().allProducts;
    
    setState(() {
      _generatingAI = true;
      _added = false;
    });
    
    // Fallback filter logic if AI fails or mock data
    final fallbackFiltered = AiCatalog.all.where((item) {
      bool goalMatch = _activeGoalId == 'balanced' || 
                       item.dietTags.contains(_activeGoalId) ||
                       item.dietTags.contains('balanced');
      bool catMatch = _activeCategory == 'All' || item.category == _activeCategory;
      return goalMatch && catMatch;
    }).map((item) {
      final scaleFactor = familySize > 4 ? familySize * 0.8 : familySize.toDouble();
      return item.copyWith(
        recommendedQty: (item.baseQty * scaleFactor).ceil().clamp(1, 99),
      );
    }).toList();

    try {
      final aiResult = await AiService.instance.generateDietPlan(products, _currentGoal.label, familySize);
      
      if (aiResult.isNotEmpty) {
        // Map AI result to DietItems
        List<DietItem> newBundle = [];
        for (var data in aiResult) {
          final pId = data['id'].toString();
          final qty = int.tryParse(data['qty'].toString()) ?? 1;
          
          final prod = products.where((p) => p.id == pId).firstOrNull;
          if (prod != null) {
            newBundle.add(DietItem(
              id: prod.id,
              name: prod.name,
              price: prod.price,
              category: prod.category,
              dietTags: prod.dietGoals,
              baseQty: 1,
              recommendedQty: qty,
              cals: prod.calories.toDouble(),
              proteinG: prod.proteinG,
              carbsG: prod.carbsG,
              fatsG: prod.fatsG,
              emoji: '✨',
              imageUrl: prod.imageUrl,
            ));
          }
        }
        
        if (newBundle.isNotEmpty) {
          if (mounted) setState(() {
            _bundle = newBundle;
            _generatingAI = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('AI Diet Plan Failed: $e');
    }

    if (mounted) {
      setState(() {
        _bundle = fallbackFiltered;
        _generatingAI = false;
      });
    }
  }

  void _setGoal(String id) {
    setState(() => _activeGoalId = id);
    _rebuildBundle();
  }

  void _setCategory(String cat) {
    setState(() => _activeCategory = cat);
    _rebuildBundle();
  }

  void _changeQty(String id, int delta) {
    setState(() {
      _bundle = _bundle
          .map((item) {
            if (item.id == id) {
              final next = (item.recommendedQty + delta).clamp(0, 99);
              return item.copyWith(recommendedQty: next);
            }
            return item;
          })
          .where((item) => item.recommendedQty > 0)
          .toList();
      _added = false;
    });
  }

  double get _totalCost =>
      _bundle.fold(0, (s, i) => s + i.lineTotal);

  double get _totalCals =>
      _bundle.fold(0, (s, i) => s + i.cals * i.recommendedQty);

  Future<void> _addAllToCart() async {
    setState(() => _adding = true);
    final cart = context.read<CartProvider>();
    for (final item in _bundle) {
      if (item.recommendedQty > 0) {
        for (var n = 0; n < item.recommendedQty; n++) {
          cart.addToCartById(
            id: item.id,
            providerId: 'ai-smart-planner',
            name: item.name,
            price: item.price,
            imageUrl:
                '${AppConstants.baseUrl}${item.imageUrl}',
          );
        }
      }
    }
    setState(() {
      _adding = false;
      _added = true;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Smart Diet Bundle added to cart!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  DietGoal get _currentGoal =>
      DietGoal.all.firstWhere((g) => g.id == _activeGoalId,
          orElse: () => DietGoal.all.first);

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesProvider>().preferences;
    final weeklyBudget = prefs.monthlyBudget / 4;
    final overBudget = _totalCost > weeklyBudget;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Gradient header ──
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF4F46E5),
                      Color(0xFF7C3AED),
                      Color(0xFFEC4899),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding:
                        const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 48),
                        const Text('✨',
                            style: TextStyle(fontSize: 36)),
                        const SizedBox(height: 8),
                        const Text(
                          'AI Smart Diet Bundle',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'For ${prefs.familySize} ${prefs.familySize > 1 ? 'people' : 'person'} · ${_currentGoal.label.toUpperCase()}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Goal selector ──
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: DietGoal.all.length,
                    itemBuilder: (_, i) {
                      final goal = DietGoal.all[i];
                      final sel = goal.id == _activeGoalId;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => _setGoal(goal.id),
                          child: AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: sel
                                  ? const Color(0xFF4F46E5)
                                  : AppTheme.surface,
                              borderRadius:
                                  BorderRadius.circular(22),
                              border: Border.all(
                                color: sel
                                    ? const Color(0xFF4F46E5)
                                    : AppTheme.border,
                              ),
                              boxShadow: sel
                                  ? [
                                      BoxShadow(
                                        color: const Color(
                                                0xFF4F46E5)
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset:
                                            const Offset(0, 2),
                                      )
                                    ]
                                  : [],
                            ),
                            child: Text(
                              '${goal.emoji} ${goal.label}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: sel
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Category selector ──
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (_, i) {
                      final cat = _categories[i];
                      final sel = cat['label'] == _activeCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => _setCategory(cat['label']!),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: sel ? const Color(0xFFEC4899) : AppTheme.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: sel ? const Color(0xFFEC4899) : AppTheme.border,
                              ),
                              boxShadow: sel ? [
                                BoxShadow(
                                  color: const Color(0xFFEC4899).withOpacity(0.3),
                                  blurRadius: 8, offset: const Offset(0, 2),
                                )
                              ] : [],
                            ),
                            child: Text(
                              '${cat['icon']} ${cat['label']}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Stats bar ──

                const SizedBox(height: 16),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    _StatChip(
                      label: 'Total Cost',
                      value:
                          '₹${_totalCost.toStringAsFixed(0)}',
                      color: overBudget
                          ? AppTheme.danger
                          : AppTheme.primary,
                      icon: overBudget
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_outline,
                    ),
                    const SizedBox(width: 10),
                    _StatChip(
                      label: 'Weekly Budget',
                      value:
                          '₹${weeklyBudget.toStringAsFixed(0)}',
                      color: AppTheme.textSecondary,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                    const SizedBox(width: 10),
                    _StatChip(
                      label: 'Total Cals',
                      value:
                          '${_totalCals.toStringAsFixed(0)} kcal',
                      color: AppTheme.warning,
                      icon: Icons.local_fire_department_outlined,
                    ),
                  ]),
                ),

                if (overBudget)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        16, 12, 16, 0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppTheme.danger, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Bundle cost ₹${_totalCost.toStringAsFixed(0)} exceeds weekly budget ₹${weeklyBudget.toStringAsFixed(0)}. Consider removing some items.',
                            style: const TextStyle(
                                color: AppTheme.danger,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ]),
                    ),
                  ),

                // ── Macro breakdown ──
                const SizedBox(height: 16),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  child: _MacroBar(goal: _currentGoal),
                ),

                // ── Item list ──
                const SizedBox(height: 16),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_bundle.length} items in bundle',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15),
                      ),
                      Text(
                        '${_currentGoal.emoji} ${_currentGoal.label}',
                        style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                if (_generatingAI)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16),
                    itemCount: _bundle.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (_, i) => _BundleItemTile(
                      item: _bundle[i],
                      onIncrease: () =>
                          _changeQty(_bundle[i].id, 1),
                      onDecrease: () =>
                          _changeQty(_bundle[i].id, -1),
                    ),
                  ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),

      // ── Fixed add-to-cart bar ──
      bottomNavigationBar: SafeArea(
        child: Container(
          padding:
              const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(
                top: BorderSide(color: AppTheme.border)),
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _added
                    ? AppTheme.primary
                    : const Color(0xFF4F46E5),
              ),
              onPressed: (_adding || _bundle.isEmpty)
                  ? null
                  : _addAllToCart,
              child: _adding
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white),
                    )
                  : Text(
                      _added
                          ? '✅ Added to Cart!'
                          : '🛒 Add Smart Bundle · ₹${_totalCost.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final DietGoal goal;
  const _MacroBar({required this.goal});

  @override
  Widget build(BuildContext context) {
    final p = goal.macros['p'] ?? 0;
    final c = goal.macros['c'] ?? 0;
    final f = goal.macros['f'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Macro targets · ${goal.description}',
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          _MacroRow('Protein', p, const Color(0xFF4F46E5)),
          const SizedBox(height: 6),
          _MacroRow('Carbs', c, AppTheme.warning),
          const SizedBox(height: 6),
          _MacroRow('Fats', f, AppTheme.danger),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  final String label;
  final int pct;
  final Color color;
  const _MacroRow(this.label, this.pct, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      SizedBox(
          width: 56,
          child: Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600))),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct / 100,
            color: color,
            backgroundColor: color.withOpacity(0.15),
            minHeight: 8,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text('$pct%',
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color)),
    ]);
  }
}

class _BundleItemTile extends StatelessWidget {
  final DietItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const _BundleItemTile({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(children: [
        // Image / emoji
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56,
            height: 56,
            child: CachedNetworkImage(
              imageUrl:
                  '${AppConstants.baseUrl}${item.imageUrl}',
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: AppTheme.primaryLight,
                child: Center(
                  child: Text(item.emoji,
                      style:
                          const TextStyle(fontSize: 26)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(
                '${item.cals.toInt()} kcal · P:${item.proteinG}g · C:${item.carbsG}g · F:${item.fatsG}g',
                style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                '₹${item.price.toStringAsFixed(0)} × ${item.recommendedQty} = ₹${item.lineTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppTheme.primary),
              ),
            ],
          ),
        ),

        // Qty controls
        Row(children: [
          _SmallBtn(
              icon: Icons.remove,
              onTap: onDecrease),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 10),
            child: Text('${item.recommendedQty}',
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15)),
          ),
          _SmallBtn(icon: Icons.add, onTap: onIncrease),
        ]),
      ]),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SmallBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon,
            size: 14, color: AppTheme.primary),
      ),
    );
  }
}
