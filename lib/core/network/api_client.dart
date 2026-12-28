import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/auth/services/auth_session_store.dart';
import '../config/api_config.dart';
import '../errors/app_exception.dart';
import '../utils/api_logger.dart';

/// Shared HTTP client that attaches the active JWT Bearer token, logs requests
/// cleanly in debug mode, and converts API errors into [AppException].
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    AuthSessionStore? sessionStore,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _sessionStore = sessionStore ?? AuthSessionStore.instance;

  final http.Client _client;
  final String _baseUrl;
  final AuthSessionStore _sessionStore;

  static const _timeout = Duration(seconds: 10);

  /// Optional global hook triggered when an authenticated API call returns 401
  /// (e.g. token expired or revoked on server).
  static void Function(String message)? onUnauthorized;

  Uri _buildUri(String path, [Map<String, String>? query]) {
    final raw = '$_baseUrl$path';
    final uri = Uri.parse(raw);
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Map<String, String> _headers() {
    final token = _sessionStore.token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) =>
      _send('GET', _buildUri(path, query));

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool maskBodyLog = false,
  }) =>
      _send('POST', _buildUri(path), body: body, maskBodyLog: maskBodyLog);

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PUT', _buildUri(path), body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PATCH', _buildUri(path), body: body);

  Future<Map<String, dynamic>> delete(String path) =>
      _send('DELETE', _buildUri(path));

  Future<Map<String, dynamic>> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    bool maskBodyLog = false,
  }) async {
    final url = uri.toString();
    final stopwatch = Stopwatch()..start();
    ApiLogger.request(method, url);

    try {
      final headers = _headers();
      final encoded = body != null ? jsonEncode(body) : null;

      final Future<http.Response> requestFuture = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: encoded),
        'PUT' => _client.put(uri, headers: headers, body: encoded),
        'PATCH' => _client.patch(uri, headers: headers, body: encoded),
        'DELETE' => _client.delete(uri, headers: headers),
        _ => throw AppException.badRequest('Unsupported HTTP method: $method'),
      };

      final response = await requestFuture.timeout(_timeout);
      stopwatch.stop();

      final decoded = response.body.trim().isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded['message'] as String? ??
            'Request failed (${response.statusCode}).';
        ApiLogger.error(
          method,
          url,
          'HTTP ${response.statusCode}: $message',
        );
        if (response.statusCode == 401 && _sessionStore.hasSession) {
          await _sessionStore.clear();
          onUnauthorized?.call(message);
        }
        throw AppException(
          message,
          statusCode: response.statusCode,
          code: decoded['code'] as String?,
        );
      }

      ApiLogger.response(
        method,
        url,
        statusCode: response.statusCode,
        elapsedMs: stopwatch.elapsedMilliseconds,
        summary: decoded['message'] as String?,
        body: maskBodyLog ? null : response.body,
      );
      return decoded;
    } on AppException {
      rethrow;
    } on TimeoutException {
      stopwatch.stop();
      final msg =
          'Request timed out at $url. Ensure LedgerFlow-Backend is running on the same Wi-Fi.';
      ApiLogger.error(method, url, msg);
      throw AppException(msg, statusCode: 504);
    } catch (e) {
      stopwatch.stop();
      final msg = 'Could not reach server at $url.\n($e)';
      ApiLogger.error(method, url, msg);
      throw AppException(msg, statusCode: 503);
    }
  }
}
