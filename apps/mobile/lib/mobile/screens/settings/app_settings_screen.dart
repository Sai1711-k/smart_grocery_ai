import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  static const _languages = [
    'English', 'Hindi', 'Telugu', 'Tamil',
    'Kannada', 'Malayalam', 'Spanish',
  ];

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('App Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Dark mode
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.dark_mode_outlined,
                      size: 18, color: Colors.indigo),
                ),
                title: const Text('Dark Mode',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Switch to dark theme'),
                value: prefs.darkMode,
                activeColor: AppTheme.primary,
                onChanged: (v) => prefs.setDarkMode(v),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Language
          _SettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.language,
                        size: 18, color: AppTheme.primary),
                  ),
                  const SizedBox(width: 12),
                  const Text('Language',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                ]),
              ),
              const Divider(height: 1),
              ..._languages.map((lang) {
                final sel = prefs.language == lang;
                return ListTile(
                  title: Text(lang,
                      style: TextStyle(
                          fontWeight: sel
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: sel
                              ? AppTheme.primary
                              : AppTheme.textPrimary)),
                  trailing: sel
                      ? const Icon(Icons.check_circle,
                          color: AppTheme.primary, size: 20)
                      : null,
                  onTap: () => prefs.setLanguage(lang),
                );
              }),
            ],
          ),

          const SizedBox(height: 16),

          // App info
          _SettingsCard(
            children: [
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_outline,
                      size: 18, color: AppTheme.primary),
                ),
                title: const Text('App Version',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                trailing: const Text('1.0.0',
                    style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600)),
              ),
              const Divider(height: 1, indent: 68),
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.shopping_basket,
                      size: 18, color: Colors.orange),
                ),
                title: const Text('Smart Grocery AI',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Fresh groceries in 10 minutes'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(children: children),
    );
  }
}
