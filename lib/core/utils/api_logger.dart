import 'package:flutter/foundation.dart';

/// Prints clean API debug logs in the console during development (debug mode only).
class ApiLogger {
  ApiLogger._();

  static void request(String method, String url) {
    if (!kDebugMode) return;
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('[API →] $method $url');
  }

  static void response(
    String method,
    String url, {
    required int statusCode,
    required int elapsedMs,
    String? summary,
    String? body,
  }) {
    if (!kDebugMode) return;
    debugPrint('[API ←] $method $url | Status: $statusCode (${elapsedMs}ms)');
    if (summary != null) debugPrint('[API ✓] $summary');
    if (body != null) debugPrint('[API BODY] $body');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static void error(String method, String url, String message) {
    if (!kDebugMode) return;
    debugPrint('[API ✗] $method $url');
    debugPrint('[API ERROR] $message');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }
}
