import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/data_sync_bus.dart';

/// REST endpoint (Owner only):
/// - POST /api/settings/reset
class SettingsRepository {
  SettingsRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<void> clearBusinessData() async {
    await _client.post(ApiConfig.settingsResetPath);
    DataSyncBus.instance.notify({SyncEvent.all});
  }
}
