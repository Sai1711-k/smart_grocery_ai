// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeTitle => 'Welcome back 👋';

  @override
  String get welcomeSubtitle => 'Sign in to your fresh grocery account';

  @override
  String get createAccountTitle => 'Create account ✨';

  @override
  String get createAccountSubtitle => 'Join Smart Grocery AI today';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => '••••••••';

  @override
  String get nameLabel => 'Full name';

  @override
  String get nameHint => 'Your name';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get hasAccount => 'Already have an account? ';

  @override
  String get createAccount => 'Create Account';

  @override
  String get catAll => 'All';

  @override
  String get catDairy => 'Dairy';

  @override
  String get catVegetables => 'Vegetables';

  @override
  String get catFruits => 'Fruits';

  @override
  String get catGrains => 'Grains';

  @override
  String get catMeat => 'Meat';

  @override
  String get catBakery => 'Bakery';

  @override
  String get catSnacks => 'Snacks';

  @override
  String get catBeverages => 'Beverages';

  @override
  String get searchHint => 'Search fresh groceries...';
}
