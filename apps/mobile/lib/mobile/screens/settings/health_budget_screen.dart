import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';

class HealthBudgetScreen extends StatefulWidget {
  const HealthBudgetScreen({super.key});

  @override
  State<HealthBudgetScreen> createState() => _HealthBudgetScreenState();
}

class _HealthBudgetScreenState extends State<HealthBudgetScreen> {
  late double _budget;
  late int _familySize;
  late Set<String> _dietary;

  static const _dietaryOptions = [
    ('balanced', '🎯', 'Balanced'),
    ('veg', '🥬', 'Vegetarian'),
    ('vegan', '🌱', 'Vegan'),
    ('high-protein', '💪', 'High Protein'),
    ('keto', '🥑', 'Keto'),
    ('weight-loss', '🔥', 'Weight Loss'),
    ('dairy-free', '🚫🥛', 'Dairy Free'),
    ('gluten-free', '🌾', 'Gluten Free'),
    ('organic', '🥦', 'Organic'),
  ];

  @override
  void initState() {
    super.initState();
    final prefs = context.read<PreferencesProvider>().preferences;
    _budget = prefs.monthlyBudget;
    _familySize = prefs.familySize;
    _dietary = Set.from(prefs.dietary);
  }

  Future<void> _save() async {
    await context.read<PreferencesProvider>().updatePreferences(
          context
              .read<PreferencesProvider>()
              .preferences
              .copyWith(
                monthlyBudget: _budget,
                familySize: _familySize,
                dietary: _dietary.toList(),
              ),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences saved!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health & Budget'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save',
                style: TextStyle(color: Colors.white,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Monthly budget
            _SectionHeader(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Monthly Budget'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('₹${_budget.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w900,
                        color: AppTheme.primary)),
                Text('₹${(_budget / 4).toStringAsFixed(0)}/week',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
              ],
            ),
            Slider(
              value: _budget,
              min: 1000,
              max: 50000,
              divisions: 49,
              activeColor: AppTheme.primary,
              onChanged: (v) => setState(() => _budget = v),
            ),

            const SizedBox(height: 24),

            // Family size
            _SectionHeader(
                icon: Icons.people_outline, title: 'Family Size'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _QtyBtn(
                  icon: Icons.remove,
                  onTap: () {
                    if (_familySize > 1) {
                      setState(() => _familySize--);
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(children: [
                    Text('$_familySize',
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900)),
                    Text(_familySize == 1 ? 'person' : 'people',
                        style: const TextStyle(
                            color: AppTheme.textSecondary)),
                  ]),
                ),
                _QtyBtn(
                  icon: Icons.add,
                  onTap: () {
                    if (_familySize < 20) {
                      setState(() => _familySize++);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Dietary preferences
            _SectionHeader(
                icon: Icons.restaurant_outlined,
                title: 'Dietary Preferences'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _dietaryOptions.map((opt) {
                final (id, emoji, label) = opt;
                final sel = _dietary.contains(id);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (sel) {
                      _dietary.remove(id);
                    } else {
                      _dietary.add(id);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppTheme.primary
                          : AppTheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: sel
                              ? AppTheme.primary
                              : AppTheme.border),
                    ),
                    child: Text('$emoji $label',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: sel
                                ? Colors.white
                                : AppTheme.textPrimary)),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save Preferences')),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: AppTheme.primary),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w800)),
    ]);
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primary),
      ),
    );
  }
}
