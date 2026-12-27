import '../../../core/mock_data/mock_database.dart';
import '../models/audit_log_model.dart';

/// Future REST endpoint (Owner only):
/// - GET /api/audit-logs?entityType=&search=
abstract class AuditLogRepository {
  Future<List<AuditLogModel>> getAuditLogs({
    String entityType = 'All',
    String search = '',
  });
}

class MockAuditLogRepository implements AuditLogRepository {
  MockAuditLogRepository({MockDatabase? db})
      : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<List<AuditLogModel>> getAuditLogs({
    String entityType = 'All',
    String search = '',
  }) async {
    // GET /api/audit-logs (Owner only)
    await _db.simulateRequest(minMs: 350, maxMs: 650);
    _db.requireOwner();
    final query = search.trim().toLowerCase();

    return _db.rawAuditLogs.where((log) {
      if (entityType != 'All' &&
          log.entityType.toLowerCase() != entityType.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchSummary = log.summary.toLowerCase().contains(query);
        final matchAction = log.action.toLowerCase().contains(query);
        final matchUser = log.userName.toLowerCase().contains(query);
        if (!matchSummary && !matchAction && !matchUser) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
