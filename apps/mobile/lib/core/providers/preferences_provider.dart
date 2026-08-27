import 'package:flutter/foundation.dart';
import 'package:smart_grocery_ai/core/models/user_preferences.dart';
import 'package:smart_grocery_ai/core/services/storage_service.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

class PreferencesProvider extends ChangeNotifier {
  final _storage = StorageService.instance;

  UserPreferences _prefs = const UserPreferences();
  bool _darkMode = false;
  String _language = 'English';
  String _activeAddress = AppConstants.defaultAddress;

  UserPreferences get preferences => _prefs;
  bool get darkMode => _darkMode;
  String get language => _language;
  String get activeAddress => _activeAddress;

  // ─── Initialize from storage ───────────────────────────────────────────

  Future<void> initialize() async {
    final prefsJson =
        await _storage.readJson(AppConstants.keyPreferences);
    if (prefsJson != null) {
      _prefs = UserPreferences.fromJson(prefsJson);
    }

    _darkMode = await _storage.readBool(AppConstants.keyDarkMode) ?? false;
    _language = await _storage.readString(AppConstants.keyLanguage) ?? 'English';
    _activeAddress =
        await _storage.readString(AppConstants.keyActiveAddress) ??
            AppConstants.defaultAddress;

    notifyListeners();
  }

  // ─── Preferences ───────────────────────────────────────────────────────

  Future<void> updatePreferences(UserPreferences prefs) async {
    _prefs = prefs;
    await _storage.saveJson(AppConstants.keyPreferences, prefs.toJson());
    notifyListeners();
  }

  Future<void> setFamilySize(int size) =>
      updatePreferences(_prefs.copyWith(familySize: size));

  Future<void> setMonthlyBudget(double budget) =>
      updatePreferences(_prefs.copyWith(monthlyBudget: budget));

  Future<void> toggleDietary(String tag) {
    final current = List<String>.from(_prefs.dietary);
    if (current.contains(tag)) {
      current.remove(tag);
    } else {
      current.add(tag);
    }
    return updatePreferences(_prefs.copyWith(dietary: current));
  }

  // ─── Dark mode ─────────────────────────────────────────────────────────

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await _storage.saveBool(AppConstants.keyDarkMode, value);
    notifyListeners();
  }

  // ─── Language ──────────────────────────────────────────────────────────

  Future<void> setLanguage(String lang) async {
    _language = lang;
    await _storage.saveString(AppConstants.keyLanguage, lang);
    notifyListeners();
  }

  // ─── Address ───────────────────────────────────────────────────────────

  Future<void> setActiveAddress(String address) async {
    _activeAddress = address;
    await _storage.saveString(AppConstants.keyActiveAddress, address);
    notifyListeners();
  }

  // ─── i18n helper ───────────────────────────────────────────────────────

  static const Map<String, Map<String, String>> _translations = {
    'English': {
      'home': 'Home', 'categories': 'Categories', 'cart': 'Cart',
      'orders': 'Orders', 'profile': 'Profile',
      'health_budget': 'Health & Budget', 'ai_planner': 'AI Diet Planner',
      'settings': 'Settings', 'logout': 'Logout',
      'welcome_fresh': 'Fresh groceries in 10 minutes',
      'search_hint': 'Search groceries...',
    },
    'Hindi': {
      'home': 'होम', 'categories': 'श्रेणियां', 'cart': 'कार्ट',
      'orders': 'ऑर्डर', 'profile': 'प्रोफ़ाइल',
      'health_budget': 'स्वास्थ्य और बजट', 'ai_planner': 'एआई डाइट प्लानर',
      'settings': 'सेटिंग्स', 'logout': 'लॉग आउट',
      'welcome_fresh': '10 मिनट में ताज़ा सामान',
      'search_hint': 'किराना खोजें...',
    },
    'Telugu': {
      'home': 'హోమ్', 'categories': 'వర్గాలు', 'cart': 'కార్ట్',
      'orders': 'ఆర్డర్లు', 'profile': 'ప్రొఫైల్',
      'health_budget': 'ఆరోగ్యం & బడ్జెట్', 'ai_planner': 'AI డైట్ ప్లానర్',
      'settings': 'సెట్టింగ్‌లు', 'logout': 'లాగ్ అవుట్',
      'welcome_fresh': '10 నిమిషాల్లో తాజా గ్రాసరీలు',
      'search_hint': 'గ్రాసరీలు వెతకండి...',
    },
    'Tamil': {
      'home': 'முகப்பு', 'categories': 'வகைகள்', 'cart': 'கூடை',
      'orders': 'ஆர்டர்கள்', 'profile': 'சுயவிவரம்',
      'health_budget': 'சுகாதாரம் & பட்ஜெட்', 'ai_planner': 'AI டயட் பிளானர்',
      'settings': 'அமைப்புகள்', 'logout': 'வெளியேறு',
      'welcome_fresh': '10 நிமிடங்களில் புதிய பொருட்கள்',
      'search_hint': 'பொருட்களை தேடுங்கள்...',
    },
  };

  String t(String key) {
    return _translations[_language]?[key] ??
        _translations['English']?[key] ??
        key;
  }
}
