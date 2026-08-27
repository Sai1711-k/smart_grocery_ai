import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

/// Secure storage for sensitive auth tokens.
/// SharedPreferences for non-sensitive app state.
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ─── Secure (tokens) ──────────────────────────────────────────────────────

  Future<void> saveToken(String token) =>
      _secure.write(key: AppConstants.keyAccessToken, value: token);

  Future<String?> readToken() =>
      _secure.read(key: AppConstants.keyAccessToken);

  Future<void> saveRefreshToken(String token) =>
      _secure.write(key: AppConstants.keyRefreshToken, value: token);

  Future<String?> readRefreshToken() =>
      _secure.read(key: AppConstants.keyRefreshToken);

  Future<void> clearTokens() async {
    await _secure.delete(key: AppConstants.keyAccessToken);
    await _secure.delete(key: AppConstants.keyRefreshToken);
  }

  // ─── SharedPreferences (non-sensitive) ───────────────────────────────────

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> saveString(String key, String value) async =>
      (await _prefs).setString(key, value);

  Future<String?> readString(String key) async =>
      (await _prefs).getString(key);

  Future<void> saveBool(String key, bool value) async =>
      (await _prefs).setBool(key, value);

  Future<bool?> readBool(String key) async =>
      (await _prefs).getBool(key);

  Future<void> saveJson(String key, Map<String, dynamic> value) async =>
      (await _prefs).setString(key, jsonEncode(value));

  Future<Map<String, dynamic>?> readJson(String key) async {
    final s = (await _prefs).getString(key);
    if (s == null) return null;
    try {
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveJsonList(String key, List<Map<String, dynamic>> value) async =>
      (await _prefs).setString(key, jsonEncode(value));

  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    final s = (await _prefs).getString(key);
    if (s == null) return [];
    try {
      final list = jsonDecode(s) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> remove(String key) async =>
      (await _prefs).remove(key);

  Future<void> clearAll() async {
    await clearTokens();
    final p = await _prefs;
    await p.clear();
  }
}
