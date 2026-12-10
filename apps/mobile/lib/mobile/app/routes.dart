import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/mobile/screens/splash/splash_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/auth/login_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/auth/register_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/auth/otp_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/auth/forgot_password_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/home/home_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/products/product_detail_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/cart/cart_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/cart/address_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/cart/payment_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/orders/orders_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/delivery/delivery_partner_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/profile/profile_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/ai_planner/ai_planner_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/ai_planner/chat_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/ai_planner/budget_planner_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/settings_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/delivery_addresses_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/payment_methods_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/notifications_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/app_settings_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/help_support_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/settings/health_budget_screen.dart';
import 'package:smart_grocery_ai/mobile/screens/notifications/notification_screen.dart';
import 'package:smart_grocery_ai/core/models/product.dart';

// Named routes
class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const otp = '/otp';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const productDetail = '/product/:id';
  static const cart = '/cart';
  static const address = '/address';
  static const payment = '/payment';
  static const orders = '/orders';
  static const deliveryPartner = '/delivery';
  static const profile = '/profile';
  static const chat = '/chat';
  static const aiPlanner = '/ai-planner';
  static const budgetPlanner = '/budget-planner';
  static const settings = '/settings';
  static const settingsAddresses = '/settings/addresses';
  static const settingsPayments = '/settings/payments';
  static const settingsNotifications = '/settings/notifications';
  static const settingsApp = '/settings/app';
  static const settingsHelp = '/settings/help';
  static const settingsHealthBudget = '/settings/health-budget';
  static const notifications = '/notifications';
}

GoRouter createRouter(BuildContext context) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final auth = context.read<AuthProvider>();
      final loggingIn = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.otp ||
          state.matchedLocation == AppRoutes.forgotPassword ||
          state.matchedLocation == AppRoutes.splash;

      if (!auth.isAuthenticated && !loggingIn) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OtpScreen(
            email: extra['email'] as String? ?? '',
            mode: extra['mode'] as String? ?? 'signup',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (_, state) {
          final product = state.extra as Product?;
          final id = state.pathParameters['id'] ?? '';
          return ProductDetailScreen(product: product, productId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.address,
        builder: (_, __) => const AddressScreen(),
      ),
      GoRoute(
        path: AppRoutes.payment,
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return PaymentScreen(
            totalAmount: (extra['totalAmount'] as num?)?.toDouble() ?? 0,
            deliveryAddress: extra['deliveryAddress'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OrdersScreen(initialOrderId: extra['orderId'] as String?);
        },
      ),
      GoRoute(
        path: AppRoutes.deliveryPartner,
        builder: (_, __) => const DeliveryPartnerScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiPlanner,
        builder: (_, __) => const AiPlannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.budgetPlanner,
        builder: (_, __) => const BudgetPlannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsAddresses,
        builder: (_, __) => const DeliveryAddressesScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsPayments,
        builder: (_, __) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsNotifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsApp,
        builder: (_, __) => const AppSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsHelp,
        builder: (_, __) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsHealthBudget,
        builder: (_, __) => const HealthBudgetScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (_, __) => const ChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
}
