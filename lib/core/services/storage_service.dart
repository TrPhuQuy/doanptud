import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Manages auth token, user session, and theme preference
class StorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Token
  String? get token => _prefs.getString(kTokenKey);
  Future<void> setToken(String token) => _prefs.setString(kTokenKey, token);
  Future<void> clearToken() => _prefs.remove(kTokenKey);

  // User ID
  int? get userId => _prefs.getInt(kUserIdKey);
  Future<void> setUserId(int id) => _prefs.setInt(kUserIdKey, id);

  // Firebase UID
  String? get firebaseUid => _prefs.getString(kFirebaseUidKey);
  Future<void> setFirebaseUid(String uid) =>
      _prefs.setString(kFirebaseUidKey, uid);

  // Theme
  String get themeMode => _prefs.getString(kThemeModeKey) ?? 'system';
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(kThemeModeKey, mode);

  // Currency
  String get currency => _prefs.getString(kCurrencyKey) ?? kDefaultCurrency;
  Future<void> setCurrency(String currency) =>
      _prefs.setString(kCurrencyKey, currency);

  // Remember login
  bool get rememberLogin => _prefs.getBool(kRememberLoginKey) ?? false;
  Future<void> setRememberLogin(bool value) =>
      _prefs.setBool(kRememberLoginKey, value);

  // Check if user is logged in
  bool get isLoggedIn => token != null && userId != null;

  // Clear session on logout
  Future<void> clearSession() async {
    await _prefs.remove(kTokenKey);
    await _prefs.remove(kUserIdKey);
    await _prefs.remove(kFirebaseUidKey);
  }
}
