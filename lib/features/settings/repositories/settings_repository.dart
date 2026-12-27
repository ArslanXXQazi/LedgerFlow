import '../../../core/mock_data/mock_database.dart';

class SettingsRepository {
  SettingsRepository({MockDatabase? db}) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  bool get simulateNetworkError => _db.simulateNetworkError;

  void setSimulateNetworkError(bool enabled) {
    _db.simulateNetworkError = enabled;
  }

  Future<void> resetDemoData() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _db.resetDemoData();
  }
}
