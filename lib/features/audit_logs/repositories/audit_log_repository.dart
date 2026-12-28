import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/audit_log_model.dart';

/// REST endpoint (Owner only):
/// - GET /api/audit-logs?entityType=&search=
abstract class AuditLogRepository {
  Future<List<AuditLogModel>> getAuditLogs({
    String entityType = 'All',
    String search = '',
  });
}

class ApiAuditLogRepository implements AuditLogRepository {
  ApiAuditLogRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<List<AuditLogModel>> getAuditLogs({
    String entityType = 'All',
    String search = '',
  }) async {
    final res = await _client.get(
      ApiConfig.auditLogsPath,
      query: {'entityType': entityType, 'search': search},
    );
    final raw = (res['data'] as List<dynamic>?) ?? const [];
    return raw
        .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
