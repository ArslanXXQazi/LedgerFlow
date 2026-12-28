import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/data_sync_bus.dart';
import '../../auth/models/user_model.dart';

/// REST endpoints (Node.js / Express — Owner only):
/// - GET    /api/staff
/// - POST   /api/staff
/// - PUT    /api/staff/:id
/// - PATCH  /api/staff/:id/status
/// - DELETE /api/staff/:id
abstract class StaffRepository {
  Future<List<UserModel>> getStaff();
  Future<UserModel> createStaff({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });
  Future<UserModel> updateStaff({
    required String userId,
    String? fullName,
    String? phone,
  });
  Future<UserModel> toggleStaffStatus({required String userId});
  Future<void> deleteStaff({required String userId});
}

class ApiStaffRepository implements StaffRepository {
  ApiStaffRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  void _notifyChanged() =>
      DataSyncBus.instance.notify({SyncEvent.staff, SyncEvent.auditLogs});

  @override
  Future<List<UserModel>> getStaff() async {
    final res = await _client.get(ApiConfig.staffPath);
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<UserModel> createStaff({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await _client.post(
      ApiConfig.staffPath,
      maskBodyLog: true,
      body: {
        'full_name': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
      },
    );
    _notifyChanged();
    return UserModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<UserModel> updateStaff({
    required String userId,
    String? fullName,
    String? phone,
  }) async {
    final res = await _client.put(
      '${ApiConfig.staffPath}/$userId',
      body: {
        if (fullName != null) 'full_name': fullName.trim(),
        if (phone != null) 'phone': phone.trim(),
      },
    );
    _notifyChanged();
    return UserModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<UserModel> toggleStaffStatus({required String userId}) async {
    final res = await _client.patch('${ApiConfig.staffPath}/$userId/status');
    _notifyChanged();
    return UserModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }

  @override
  Future<void> deleteStaff({required String userId}) async {
    await _client.delete('${ApiConfig.staffPath}/$userId');
    _notifyChanged();
  }
}
