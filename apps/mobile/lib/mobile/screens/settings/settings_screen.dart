import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';

/// The /settings route simply redirects to /profile which is the
/// full settings hub (mirrors the web app's profile-page.tsx).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Redirect immediately — /settings is an alias for /profile
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.go(AppRoutes.profile),
    );
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
