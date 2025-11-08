import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/settings_model.dart';

/// Implementation of SettingsRepository
class SettingsRepositoryImpl implements SettingsRepository {
  final LocalDataSource _localDataSource;

  SettingsRepositoryImpl(this._localDataSource);

  @override
  Future<AppSettings> getSettings() async {
    try {
      final model = _localDataSource.getSettings();
      if (model == null) {
        // Return default settings if none exist
        final defaultSettings = AppSettings.defaultSettings();
        await saveSettings(defaultSettings);
        return defaultSettings;
      }
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to get settings: $e');
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    try {
      final model = SettingsModel.fromEntity(settings);
      await _localDataSource.saveSettings(model);
    } catch (e) {
      throw Exception('Failed to save settings: $e');
    }
  }

  @override
  Future<void> resetToDefaults() async {
    try {
      final defaultSettings = AppSettings.defaultSettings();
      await saveSettings(defaultSettings);
    } catch (e) {
      throw Exception('Failed to reset to defaults: $e');
    }
  }

  @override
  Stream<AppSettings> watchSettings() {
    try {
      return _localDataSource.watchSettings().map((model) {
        if (model == null) {
          return AppSettings.defaultSettings();
        }
        return model.toEntity();
      });
    } catch (e) {
      throw Exception('Failed to watch settings: $e');
    }
  }
}
