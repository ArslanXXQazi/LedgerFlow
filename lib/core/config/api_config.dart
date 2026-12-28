import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  /// Override anytime using:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000`
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) return 'http://localhost:5000';
    // Local Wi-Fi IP for real Android device (e.g. V2061) on the same network.
    // Android Emulator: pass --dart-define=API_BASE_URL=http://10.0.2.2:5000
    // USB + `adb reverse tcp:5000 tcp:5000`: pass http://127.0.0.1:5000
    return 'http://192.168.100.16:5000';
  }

  static String get onboardingUrl => '$baseUrl/api/onboarding';
}
