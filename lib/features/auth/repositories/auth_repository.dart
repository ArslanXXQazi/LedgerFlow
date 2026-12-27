import '../../../core/errors/app_exception.dart';
import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../models/user_model.dart';

/// Future REST endpoints (Node.js / Express):
/// - POST   /api/auth/login    { email, password } -> { token, user }
/// - POST   /api/auth/register { full_name, email, password } -> { token, user }
/// - POST   /api/auth/logout
/// - GET    /api/auth/me       -> { user }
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

class MockAuthRepository implements AuthRepository {
  MockAuthRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // POST /api/auth/login
    await _db.simulateRequest(minMs: 700, maxMs: 900);
    final normalized = email.trim().toLowerCase();
    final match = _db.rawUsers.where(
      (u) => u.email.toLowerCase() == normalized,
    );

    if (match.isEmpty) {
      throw AppException.unauthorized('No account found with this email.');
    }

    final user = match.first;
    if (user.password != password) {
      throw AppException.unauthorized('Incorrect email or password.');
    }

    if (!user.isActive) {
      throw AppException.forbidden(
        'Your account is deactivated. Please contact the shop owner.',
      );
    }

    final safeUser = user.sanitized();
    _db.currentUser = safeUser;
    _db.addAuditLog(
      action: 'user_login',
      entityType: 'auth',
      entityId: safeUser.id,
      summary: '${safeUser.fullName} signed in (${safeUser.role.value}).',
      user: safeUser,
    );
    DataSyncBus.instance.notify({SyncEvent.auditLogs});
    return safeUser;
  }

  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    // POST /api/auth/register (creates an owner account in demo mode)
    await _db.simulateRequest(minMs: 700, maxMs: 900);
    final normalized = email.trim().toLowerCase();
    final exists = _db.rawUsers.any(
      (u) => u.email.toLowerCase() == normalized,
    );

    if (exists) {
      throw AppException.conflict('An account with this email already exists.');
    }

    final newUser = UserModel(
      id: _db.nextId('u'),
      fullName: fullName.trim(),
      email: normalized,
      password: password,
      role: UserRole.owner,
      isActive: true,
      createdAt: DateTime.now(),
    );

    _db.rawUsers.add(newUser);
    final safeUser = newUser.sanitized();
    _db.currentUser = safeUser;
    _db.addAuditLog(
      action: 'user_signup',
      entityType: 'auth',
      entityId: safeUser.id,
      summary: 'New owner account registered: ${safeUser.fullName}.',
      user: safeUser,
    );
    DataSyncBus.instance.notify({SyncEvent.auditLogs, SyncEvent.staff});
    return safeUser;
  }

  @override
  Future<void> logout() async {
    // POST /api/auth/logout
    await _db.simulateRequest(minMs: 250, maxMs: 400);
    final user = _db.currentUser;
    if (user != null) {
      _db.addAuditLog(
        action: 'user_logout',
        entityType: 'auth',
        entityId: user.id,
        summary: '${user.fullName} signed out.',
        user: user,
      );
    }
    _db.currentUser = null;
  }

  @override
  UserModel? getCurrentUser() => _db.currentUser;
}
