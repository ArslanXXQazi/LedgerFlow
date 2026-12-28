import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/api_logger.dart';
import '../../../models/onboarding_model.dart';

/// Connects to LedgerFlow Node.js backend:
/// - GET /api/onboarding
abstract class OnboardingRepository {
  Future<List<OnboardingModel>> getOnboardingSlides();
}

class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository({
    http.Client? client,
    String? endpointUrl,
  })  : _client = client ?? http.Client(),
        _endpointUrl = endpointUrl ?? ApiConfig.onboardingUrl;

  final http.Client _client;
  final String _endpointUrl;

  @override
  Future<List<OnboardingModel>> getOnboardingSlides() async {
    final stopwatch = Stopwatch()..start();
    ApiLogger.request('GET', _endpointUrl);

    try {
      final uri = Uri.parse(_endpointUrl);
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 8));

      stopwatch.stop();
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message =
            body['message'] as String? ?? 'Failed to load onboarding slides.';
        ApiLogger.error(
          'GET',
          _endpointUrl,
          'HTTP ${response.statusCode}: $message',
        );
        throw AppException(message, statusCode: response.statusCode);
      }

      final rawList = (body['data'] as List<dynamic>?) ?? const [];
      final slides = rawList
          .map((item) => OnboardingModel.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      ApiLogger.response(
        'GET',
        _endpointUrl,
        statusCode: response.statusCode,
        elapsedMs: stopwatch.elapsedMilliseconds,
        summary: 'Fetched ${slides.length} slide(s): '
            '${slides.map((s) => s.title).join(' | ')}',
        body: response.body,
      );

      return slides;
    } on AppException {
      rethrow;
    } on TimeoutException {
      stopwatch.stop();
      final msg =
          'Server timed out at $_endpointUrl. Make sure LedgerFlow-Backend is running and on the same Wi-Fi.';
      ApiLogger.error('GET', _endpointUrl, msg);
      throw AppException(msg, statusCode: 504);
    } catch (e) {
      stopwatch.stop();
      final msg =
          'Could not connect to $_endpointUrl. Ensure Node.js server is running.\n($e)';
      ApiLogger.error('GET', _endpointUrl, msg);
      throw AppException(msg, statusCode: 503);
    }
  }
}
