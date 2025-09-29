import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class StorageService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static late Box _settingsBox;
  static late Box _cacheBox;
  static late Box _userBox;

  static Future<void> init() async {
    _settingsBox = Hive.box(AppConstants.settingsBox);
    _cacheBox = Hive.box(AppConstants.cacheBox);
    _userBox = Hive.box(AppConstants.userBox);
  }

  // Secure Storage Methods (for sensitive data like tokens)
  static Future<void> setSecureString(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  static Future<String?> getSecureString(String key) async {
    return await _secureStorage.read(key: key);
  }

  static Future<void> deleteSecureString(String key) async {
    await _secureStorage.delete(key: key);
  }

  static Future<void> clearSecureStorage() async {
    await _secureStorage.deleteAll();
  }

  // Settings Storage (for app preferences)
  static Future<void> setString(String key, String value) async {
    await _settingsBox.put(key, value);
  }

  static String? getString(String key) {
    return _settingsBox.get(key);
  }

  static Future<void> removeString(String key) async {
    await _settingsBox.delete(key);
  }

  static Future<void> setInt(String key, int value) async {
    await _settingsBox.put(key, value);
  }

  static int? getInt(String key) {
    return _settingsBox.get(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _settingsBox.put(key, value);
  }

  static bool? getBool(String key) {
    return _settingsBox.get(key);
  }

  static Future<void> setDouble(String key, double value) async {
    await _settingsBox.put(key, value);
  }

  static double? getDouble(String key) {
    return _settingsBox.get(key);
  }

  static Future<void> setStringList(String key, List<String> value) async {
    await _settingsBox.put(key, value);
  }

  static List<String>? getStringList(String key) {
    final list = _settingsBox.get(key);
    return list != null ? List<String>.from(list) : null;
  }

  static Future<void> remove(String key) async {
    await _settingsBox.delete(key);
  }

  static Future<void> clearSettings() async {
    await _settingsBox.clear();
  }

  // Cache Storage (for temporary data with expiry)
  static Future<void> setCacheData(String key, dynamic data, {Duration? expiry}) async {
    final cacheItem = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'expiry': expiry?.inMilliseconds,
    };
    await _cacheBox.put(key, cacheItem);
  }

  static T? getCacheData<T>(String key) {
    final cacheItem = _cacheBox.get(key);
    if (cacheItem == null) return null;

    final timestamp = cacheItem['timestamp'] as int;
    final expiry = cacheItem['expiry'] as int?;

    if (expiry != null) {
      final expiryTime = timestamp + expiry;
      if (DateTime.now().millisecondsSinceEpoch > expiryTime) {
        _cacheBox.delete(key);
        return null;
      }
    }

    return cacheItem['data'] as T?;
  }

  static Future<void> removeCacheData(String key) async {
    await _cacheBox.delete(key);
  }

  static Future<void> clearCache() async {
    await _cacheBox.clear();
  }

  // User Data Storage (for user-specific data)
  static Future<void> setUserData(String key, dynamic data) async {
    await _userBox.put(key, data);
  }

  static T? getUserData<T>(String key) {
    return _userBox.get(key) as T?;
  }

  static Future<void> removeUserData(String key) async {
    await _userBox.delete(key);
  }

  static Future<void> clearUserData() async {
    await _userBox.clear();
  }

  // JSON Storage Helpers
  static Future<void> setJson(String key, Map<String, dynamic> json) async {
    await setString(key, jsonEncode(json));
  }

  static Map<String, dynamic>? getJson(String key) {
    final jsonString = getString(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  static Future<void> setSecureJson(String key, Map<String, dynamic> json) async {
    await setSecureString(key, jsonEncode(json));
  }

  static Future<Map<String, dynamic>?> getSecureJson(String key) async {
    final jsonString = await getSecureString(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  // Token Management
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await setSecureString(AppConstants.accessTokenKey, accessToken);
    await setSecureString(AppConstants.refreshTokenKey, refreshToken);
  }

  static Future<String?> getAccessToken() async {
    return await getSecureString(AppConstants.accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    return await getSecureString(AppConstants.refreshTokenKey);
  }

  static Future<void> clearTokens() async {
    await deleteSecureString(AppConstants.accessTokenKey);
    await deleteSecureString(AppConstants.refreshTokenKey);
  }

  // User Session Management
  static Future<void> saveUserSession(Map<String, dynamic> userData) async {
    await setSecureJson(AppConstants.userDataKey, userData);
  }

  static Future<Map<String, dynamic>?> getUserSession() async {
    return await getSecureJson(AppConstants.userDataKey);
  }

  static Future<void> clearUserSession() async {
    await deleteSecureString(AppConstants.userDataKey);
    await clearTokens();
    await clearUserData();
  }

  // Remembered email helpers
  static Future<void> setRememberedEmail(String email) async {
    await setString(AppConstants.rememberedEmailKey, email);
  }

  static String? getRememberedEmail() {
    return getString(AppConstants.rememberedEmailKey);
  }

  static Future<void> clearRememberedEmail() async {
    await removeString(AppConstants.rememberedEmailKey);
  }

  // App Settings
  static Future<void> setBiometricEnabled(bool enabled) async {
    await setBool(AppConstants.biometricEnabledKey, enabled);
  }

  static bool getBiometricEnabled() {
    return getBool(AppConstants.biometricEnabledKey) ?? false;
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    await setBool(AppConstants.notificationsEnabledKey, enabled);
  }

  static bool getNotificationsEnabled() {
    return getBool(AppConstants.notificationsEnabledKey) ?? true;
  }

  static Future<void> setLanguage(String languageCode) async {
    await setString(AppConstants.languageKey, languageCode);
  }

  static String getLanguage() {
    return getString(AppConstants.languageKey) ?? 'en';
  }

  // Cleanup expired cache items
  static Future<void> cleanupExpiredCache() async {
    final keys = _cacheBox.keys.toList();
    for (final key in keys) {
      getCacheData(key); // This will automatically remove expired items
    }
  }

  // Get storage info
  static Map<String, dynamic> getStorageInfo() {
    return {
      'settingsCount': _settingsBox.length,
      'cacheCount': _cacheBox.length,
      'userDataCount': _userBox.length,
    };
  }
}
