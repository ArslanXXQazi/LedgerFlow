import '../../../core/errors/app_exception.dart';
import '../../../core/mock_data/mock_database.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../auth/models/user_model.dart';

/// Future REST endpoints (Node.js / Express — Owner only):
/// - GET    /api/staff
/// - POST   /api/staff
/// - PATCH  /api/staff/:id/status
abstract class StaffRepository {
  Future<List<UserModel>> getStaff();
  Future<UserModel> createStaff({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });
  Future<UserModel> toggleStaffStatus({required String userId});
}

class MockStaffRepository implements StaffRepository {
  MockStaffRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<List<UserModel>> getStaff() async {
    // GET /api/staff (Owner only)
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    _db.requireOwner();
    return _db.rawUsers.map((u) => u.sanitized()).toList()
      ..sort((a, b) => a.role.index.compareTo(b.role.index));
  }

  @override
  Future<UserModel> createStaff({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    // POST /api/staff (Owner only)
    await _db.simulateRequest(minMs: 500, maxMs: 850);
    final owner = _db.requireOwner();
    final normalized = email.trim().toLowerCase();

    if (_db.rawUsers.any((u) => u.email.toLowerCase() == normalized)) {
      throw AppException.conflict('Email "$normalized" is already registered.');
    }

    final newStaff = UserModel(
      id: _db.nextId('u'),
      fullName: fullName.trim(),
      email: normalized,
      phone: phone.trim(),
      password: password,
      role: UserRole.staff,
      isActive: true,
      createdAt: DateTime.now(),
    );
    _db.rawUsers.add(newStaff);

    _db.addAuditLog(
      action: 'staff_created',
      entityType: 'staff',
      entityId: newStaff.id,
      summary: 'Added staff member ${newStaff.fullName} (${newStaff.email}).',
      user: owner,
    );
    DataSyncBus.instance.notify({SyncEvent.staff, SyncEvent.auditLogs});
    return newStaff.sanitized();
  }

  @override
  Future<UserModel> toggleStaffStatus({required String userId}) async {
    // PATCH /api/staff/:id/status (Owner only)
    await _db.simulateRequest(minMs: 400, maxMs: 700);
    final owner = _db.requireOwner();

    final idx = _db.rawUsers.indexWhere((u) => u.id == userId);
    if (idx == -1) throw AppException.notFound('User not found.');

    final existing = _db.rawUsers[idx];
    if (existing.id == owner.id) {
      throw AppException.badRequest('You cannot deactivate your own account.');
    }

    final updated = existing.copyWith(isActive: !existing.isActive);
    _db.rawUsers[idx] = updated;

    _db.addAuditLog(
      action: 'staff_status_changed',
      entityType: 'staff',
      entityId: updated.id,
      summary:
          '${updated.isActive ? 'Activated' : 'Deactivated'} staff account ${updated.fullName}.',
      user: owner,
    );
    DataSyncBus.instance.notify({SyncEvent.staff, SyncEvent.auditLogs});
    return updated.sanitized();
  }
}
