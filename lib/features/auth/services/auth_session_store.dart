import '../models/auth_session_model.dart';
import '../models/user_model.dart';

/// Holds the active JWT token and authenticated user in memory.
/// Swap with `flutter_secure_storage` later for persistence across restarts.
class AuthSessionStore {
  AuthSessionStore._();

  static final AuthSessionStore instance = AuthSessionStore._();

  String? _token;
  UserModel? _user;

  String? get token => _token;
  UserModel? get user => _user;
  bool get hasSession => _token != null && _token!.isNotEmpty && _user != null;

  void save(AuthSessionModel session) {
    _token = session.token;
    _user = session.user;
  }

  void updateUser(UserModel user) {
    _user = user;
  }

  void clear() {
    _token = null;
    _user = null;
  }
}
