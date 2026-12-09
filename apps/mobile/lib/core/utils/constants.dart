// App-wide constants

class AppConstants {
  // API — overrideable via --dart-define=BASE_URL=... / --dart-define=API_URL=...
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://smart-grocery-ai-beige.vercel.app',
  );
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://smart-grocery-ai-beige.vercel.app/api',
  );
  // Public Razorpay Key ID (secret stays strictly on backend; falls back to key_id from /create-order)
  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );

  // Storage keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUser = 'user';
  static const String keyCart = 'cart';
  static const String keyPreferences = 'preferences';
  static const String keyDarkMode = 'dark_mode';
  static const String keyLanguage = 'language';
  static const String keyActiveAddress = 'active_address';
  static const String keyUserName = 'user_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserAddress = 'user_address';
  static const String keyUserDob = 'user_dob';

  // App info
  static const String appName = 'Smart Grocery AI';
  static const String appId = 'com.smartgrocery.ai';

  // Timeouts
  static const Duration requestTimeout = Duration(seconds: 15);

  // Image base
  static const String imageBaseUrl = '$baseUrl/images/products';

  // Default values
  static const String defaultAddress = 'Select Delivery Location';
  static const double defaultMonthlyBudget = 15000;
  static const int defaultFamilySize = 1;
}
