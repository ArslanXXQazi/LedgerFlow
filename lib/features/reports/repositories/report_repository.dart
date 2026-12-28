import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/report_summary_model.dart';

/// REST endpoint (Owner only):
/// - GET /api/reports/summary?range=
abstract class ReportRepository {
  Future<ReportSummaryModel> getSummary({String range = 'This Month'});
}

class ApiReportRepository implements ReportRepository {
  ApiReportRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<ReportSummaryModel> getSummary({String range = 'This Month'}) async {
    final res = await _client.get(
      ApiConfig.reportsSummaryPath,
      query: {'range': range},
    );
    return ReportSummaryModel.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }
}
