import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/models/user_model.dart';

/// Persistent local key-value storage backed by `SharedPreferences`.
/// Stores the authenticated JWT token, cached user profile (including `id`),
/// and whether the user has already seen onboarding.
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const _keyToken = 'auth_token';
  static const _keyUserJson = 'auth_user_json';
  static const _keyHasSeenOnboarding = 'has_seen_onboarding';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? getAuthToken() => _prefs?.getString(_keyToken);

  UserModel? getCachedUser() {
    final raw = _prefs?.getString(_keyUserJson);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  bool get hasSeenOnboarding => _prefs?.getBool(_keyHasSeenOnboarding) ?? false;

  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await _prefs?.setString(_keyToken, token);
    await _prefs?.setString(_keyUserJson, jsonEncode(user.toJson()));
    await _prefs?.setBool(_keyHasSeenOnboarding, true);
  }

  Future<void> updateCachedUser(UserModel user) async {
    await _prefs?.setString(_keyUserJson, jsonEncode(user.toJson()));
  }

  Future<void> clearSession() async {
    await _prefs?.remove(_keyToken);
    await _prefs?.remove(_keyUserJson);
  }

  Future<void> setOnboardingSeen() async {
    await _prefs?.setBool(_keyHasSeenOnboarding, true);
  }
}
