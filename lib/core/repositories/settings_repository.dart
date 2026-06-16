import '../models/settings_model.dart';
import '../models/enums.dart';
import '../services/hive_service.dart';

class SettingsRepository {
  static const _settingsKey = 'app_settings';

  SettingsModel getSettings() {
    return HiveService.settingsBox.get(_settingsKey) ?? SettingsModel();
  }

  Future<void> saveSettings(SettingsModel settings) async {
    await HiveService.settingsBox.put(_settingsKey, settings);
  }

  Future<void> updateTheme(String themeMode) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(themeMode: themeMode));
  }

  Future<void> updateSyncMode(SyncMode mode) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(syncMode: mode));
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(notificationsEnabled: enabled));
  }

  Future<void> updateMotivationMorning({
    bool? enabled,
    String? time,
  }) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(
      motivationMorningEnabled: enabled,
      motivationMorningTime: time,
    ));
  }

  Future<void> updateMotivationEvening({
    bool? enabled,
    String? time,
  }) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(
      motivationEveningEnabled: enabled,
      motivationEveningTime: time,
    ));
  }

  Future<void> updateDashboardColorIndex(int index) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(dashboardColorIndex: index));
  }

  Future<void> updateDashboardTemplateIndex(int index) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(dashboardTemplateIndex: index));
  }
}
