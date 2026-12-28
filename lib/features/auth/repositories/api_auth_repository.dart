import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/api_logger.dart';
import '../models/auth_session_model.dart';
import '../models/user_model.dart';
import '../services/auth_session_store.dart';
import 'auth_repository.dart';

/// Real HTTP implementation of [AuthRepository] connected to Node.js backend:
/// - POST /api/auth/login
/// - POST /api/auth/register
/// - GET  /api/auth/me       (Bearer token)
/// - POST /api/auth/logout   (Bearer token)
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({
    http.Client? client,
    AuthSessionStore? sessionStore,
  })  : _client = client ?? http.Client(),
        _sessionStore = sessionStore ?? AuthSessionStore.instance;

  final http.Client _client;
  final AuthSessionStore _sessionStore;

  static const _timeout = Duration(seconds: 10);

  Map<String, String> _jsonHeaders({String? bearerToken}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (bearerToken != null && bearerToken.isNotEmpty)
          'Authorization': 'Bearer $bearerToken',
      };

  Map<String, dynamic> _decodeBody(String rawBody) {
    if (rawBody.trim().isEmpty) return <String, dynamic>{};
    return jsonDecode(rawBody) as Map<String, dynamic>;
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final url = ApiConfig.authLoginUrl;
    final stopwatch = Stopwatch()..start();
    // Never log raw passwords.
    ApiLogger.request('POST', url);

    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: _jsonHeaders(),
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(_timeout);

      stopwatch.stop();
      final body = _decodeBody(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message =
            body['message'] as String? ?? 'Invalid email or password.';
        ApiLogger.error('POST', url, 'HTTP ${response.statusCode}: $message');
        throw AppException(
          message,
          statusCode: response.statusCode,
          code: body['code'] as String?,
        );
      }

      final session = AuthSessionModel.fromJson(
        (body['data'] as Map<String, dynamic>?) ?? const {},
      );
      await _sessionStore.save(session);

      ApiLogger.response(
        'POST',
        url,
        statusCode: response.statusCode,
        elapsedMs: stopwatch.elapsedMilliseconds,
        summary:
            'Signed in as ${session.user.email} (${session.user.role.value}) [Saved locally]',
      );
      return session.user;
    } on AppException {
      rethrow;
    } on TimeoutException {
      stopwatch.stop();
      final msg =
          'Login timed out at $url. Ensure LedgerFlow-Backend is running on the same Wi-Fi.';
      ApiLogger.error('POST', url, msg);
      throw AppException(msg, statusCode: 504);
    } catch (e) {
      stopwatch.stop();
      final msg = 'Could not reach auth server at $url.\n($e)';
      ApiLogger.error('POST', url, msg);
      throw AppException(msg, statusCode: 503);
    }
  }

  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final url = ApiConfig.authRegisterUrl;
    final stopwatch = Stopwatch()..start();
    ApiLogger.request('POST', url);

    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: _jsonHeaders(),
            body: jsonEncode({
              'full_name': fullName.trim(),
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(_timeout);

      stopwatch.stop();
      final body = _decodeBody(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message =
            body['message'] as String? ?? 'Could not create account.';
        ApiLogger.error('POST', url, 'HTTP ${response.statusCode}: $message');
        throw AppException(
          message,
          statusCode: response.statusCode,
          code: body['code'] as String?,
        );
      }

      final session = AuthSessionModel.fromJson(
        (body['data'] as Map<String, dynamic>?) ?? const {},
      );
      await _sessionStore.save(session);

      ApiLogger.response(
        'POST',
        url,
        statusCode: response.statusCode,
        elapsedMs: stopwatch.elapsedMilliseconds,
        summary:
            'Registered ${session.user.email} (${session.user.role.value}) [Saved locally]',
      );
      return session.user;
    } on AppException {
      rethrow;
    } on TimeoutException {
      stopwatch.stop();
      final msg =
          'Sign up timed out at $url. Ensure LedgerFlow-Backend is running.';
      ApiLogger.error('POST', url, msg);
      throw AppException(msg, statusCode: 504);
    } catch (e) {
      stopwatch.stop();
      final msg = 'Could not reach auth server at $url.\n($e)';
      ApiLogger.error('POST', url, msg);
      throw AppException(msg, statusCode: 503);
    }
  }

  /// Verifies the stored JWT token against `GET /api/auth/me`.
  /// - Valid (200): refreshes cached user & returns it.
  /// - Invalid/revoked/deactivated (401/403): clears local session & returns null.
  /// - Offline/timeout: returns cached user so user isn't forced to log in again.
  Future<UserModel?> fetchCurrentProfile() async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) return null;

    final url = ApiConfig.authMeUrl;
    final stopwatch = Stopwatch()..start();
    ApiLogger.request('GET', url);

    try {
      final response = await _client
          .get(Uri.parse(url), headers: _jsonHeaders(bearerToken: token))
          .timeout(const Duration(seconds: 5));

      stopwatch.stop();
      final body = _decodeBody(response.body);

      if (response.statusCode == 401 || response.statusCode == 403) {
        ApiLogger.error(
          'GET',
          url,
          'HTTP ${response.statusCode}: session expired or account disabled',
        );
        await _sessionStore.clear();
        return null;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return _sessionStore.user;
      }

      final data = (body['data'] as Map<String, dynamic>?) ?? const {};
      final user = UserModel.fromJson(
        (data['user'] as Map<String, dynamic>?) ?? const {},
      );
      await _sessionStore.updateUser(user);

      ApiLogger.response(
        'GET',
        url,
        statusCode: response.statusCode,
        elapsedMs: stopwatch.elapsedMilliseconds,
        summary: 'Session valid for ${user.email}',
      );
      return user;
    } catch (e) {
      stopwatch.stop();
      ApiLogger.error('GET', url, 'Offline session fallback: $e');
      return _sessionStore.user;
    }
  }

  @override
  Future<void> logout() async {
    final token = _sessionStore.token;
    final url = ApiConfig.authLogoutUrl;

    if (token != null && token.isNotEmpty) {
      final stopwatch = Stopwatch()..start();
      ApiLogger.request('POST', url);
      try {
        final response = await _client
            .post(Uri.parse(url), headers: _jsonHeaders(bearerToken: token))
            .timeout(_timeout);
        stopwatch.stop();
        ApiLogger.response(
          'POST',
          url,
          statusCode: response.statusCode,
          elapsedMs: stopwatch.elapsedMilliseconds,
          summary: 'Token revoked on server',
        );
      } catch (e) {
        stopwatch.stop();
        ApiLogger.error('POST', url, 'Logout call failed (clearing local): $e');
      }
    }

    await _sessionStore.clear();
  }

  @override
  UserModel? getCurrentUser() => _sessionStore.user;
}
