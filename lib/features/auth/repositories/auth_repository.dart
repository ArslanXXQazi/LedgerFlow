import '../models/user_model.dart';

/// REST endpoints (Node.js / Express):
/// - POST   /api/auth/login    { email, password } -> { token, user }
/// - POST   /api/auth/register { full_name, email, password } -> { token, user }
/// - GET    /api/auth/me       -> { user }
/// - POST   /api/auth/logout
abstract class AuthRepository {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  });
  Future<void> logout();
  UserModel? getCurrentUser();
}
