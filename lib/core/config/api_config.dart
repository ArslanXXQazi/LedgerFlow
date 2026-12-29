import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  /// Override anytime using:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000`
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) return 'http://localhost:5000';
    // Local static Wi-Fi IP for real Android device (e.g. V2061) on the same network.
    // Android Emulator: pass --dart-define=API_BASE_URL=http://10.0.2.2:5000
    // USB + `adb reverse tcp:5000 tcp:5000`: pass http://127.0.0.1:5000
    return 'http://192.168.100.200:5000';
  }

  // Onboarding
  static String get onboardingUrl => '$baseUrl/api/onboarding';

  // Authentication
  static String get authRegisterUrl => '$baseUrl/api/auth/register';
  static String get authLoginUrl => '$baseUrl/api/auth/login';
  static String get authMeUrl => '$baseUrl/api/auth/me';
  static String get authLogoutUrl => '$baseUrl/api/auth/logout';

  // Feature REST bases
  static String get dashboardSummaryPath => '/api/dashboard/summary';
  static String get categoriesPath => '/api/categories';
  static String get productsPath => '/api/products';
  static String get customersPath => '/api/customers';
  static String get ordersPath => '/api/orders';
  static String get paymentsPath => '/api/payments';
  static String get staffPath => '/api/staff';
  static String get reportsSummaryPath => '/api/reports/summary';
  static String get auditLogsPath => '/api/audit-logs';
  static String get settingsResetPath => '/api/settings/reset';
}
