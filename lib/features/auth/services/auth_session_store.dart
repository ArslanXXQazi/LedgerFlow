import '../../../core/services/local_storage_service.dart';
import '../models/auth_session_model.dart';
import '../models/user_model.dart';

/// Holds the active JWT token and authenticated user in memory AND persists
/// them locally via [LocalStorageService] (`SharedPreferences`) so restarts
/// keep the user signed in and skip onboarding.
class AuthSessionStore {
  AuthSessionStore._();

  static final AuthSessionStore instance = AuthSessionStore._();

  final LocalStorageService _storage = LocalStorageService.instance;

  String? _token;
  UserModel? _user;

  String? get token => _token;
  UserModel? get user => _user;
  bool get hasSession => _token != null && _token!.isNotEmpty && _user != null;

  /// Loads any previously saved session on app startup.
  void hydrateFromStorage() {
    _token = _storage.getAuthToken();
    _user = _storage.getCachedUser();
    if (_token == null || _token!.isEmpty || _user == null) {
      _token = null;
      _user = null;
    }
  }

  Future<void> save(AuthSessionModel session) async {
    _token = session.token;
    _user = session.user;
    await _storage.saveSession(token: session.token, user: session.user);
  }

  Future<void> updateUser(UserModel user) async {
    _user = user;
    await _storage.updateCachedUser(user);
  }

  Future<void> clear() async {
    _token = null;
    _user = null;
    await _storage.clearSession();
  }
}
