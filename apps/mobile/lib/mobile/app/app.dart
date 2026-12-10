import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/core/providers/cart_provider.dart';
import 'package:smart_grocery_ai/core/providers/product_provider.dart';
import 'package:smart_grocery_ai/core/providers/order_provider.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';
import 'package:smart_grocery_ai/core/providers/notification_provider.dart';
import 'theme.dart';
import 'routes.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smart_grocery_ai/core/l10n/app_localizations.dart';

class SmartGroceryApp extends StatelessWidget {
  const SmartGroceryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PreferencesProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const _AppInit(),
    );
  }
}

/// Runs async initialization before handing off to the router.
class _AppInit extends StatefulWidget {
  const _AppInit();

  @override
  State<_AppInit> createState() => _AppInitState();
}

class _AppInitState extends State<_AppInit> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = context.read<PreferencesProvider>();
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();

    await prefs.initialize();
    await auth.initialize();
    await cart.initialize();

    if (mounted) {
      setState(() => _initialized = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      // Blank emerald splash while initializing
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFF059669),
          body: Center(
            child: Text(
              '🛒',
              style: TextStyle(fontSize: 56),
            ),
          ),
        ),
      );
    }
    return const _AppView();
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final _router = createRouter(context);

  @override
  Widget build(BuildContext context) {
    // Watch auth + prefs so the router redirect fires on state change
    context.watch<AuthProvider>();
    final prefs = context.watch<PreferencesProvider>();

    return MaterialApp.router(
      title: 'Smart Grocery AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: prefs.darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: () {
        switch (prefs.language) {
          case 'Telugu': return const Locale('te');
          case 'Hindi': return const Locale('hi');
          case 'Malayalam': return const Locale('ml');
          case 'Tamil': return const Locale('ta');
          default: return const Locale('en');
        }
      }(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('te', ''),
        Locale('hi', ''),
        Locale('ml', ''),
        Locale('ta', ''),
      ],
      routerConfig: _router,
    );
  }
}
