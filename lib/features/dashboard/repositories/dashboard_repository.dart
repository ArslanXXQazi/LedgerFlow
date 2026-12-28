import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/dashboard_summary_model.dart';

/// REST endpoint:
/// - GET /api/dashboard/summary
abstract class DashboardRepository {
  Future<DashboardSummaryModel> getSummary();
}

class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<DashboardSummaryModel> getSummary() async {
    final res = await _client.get(ApiConfig.dashboardSummaryPath);
    final data = (res['data'] as Map<String, dynamic>?) ?? const {};
    return DashboardSummaryModel.fromJson(data);
  }
}
