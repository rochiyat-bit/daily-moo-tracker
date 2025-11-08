import '../entities/app_settings.dart';

/// Abstract repository interface for app settings
abstract class SettingsRepository {
  /// Get current settings
  Future<AppSettings> getSettings();

  /// Save settings
  Future<void> saveSettings(AppSettings settings);

  /// Reset to default settings
  Future<void> resetToDefaults();

  /// Watch settings changes
  Stream<AppSettings> watchSettings();
}
