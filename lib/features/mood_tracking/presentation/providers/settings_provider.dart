import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../data/repositories/settings_repository_impl.dart';
import 'mood_provider.dart';

/// Provider for SettingsRepository
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final localDataSource = ref.watch(localDataSourceProvider);
  return SettingsRepositoryImpl(localDataSource);
});

/// State for app settings
class SettingsState {
  final AppSettings settings;
  final bool isLoading;
  final String? error;

  const SettingsState({
    required this.settings,
    this.isLoading = false,
    this.error,
  });

  SettingsState copyWith({
    AppSettings? settings,
    bool? isLoading,
    String? error,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// StateNotifier for managing app settings
class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository)
      : super(SettingsState(
          settings: AppSettings.defaultSettings(),
          isLoading: true,
        )) {
    loadSettings();
  }

  /// Load settings
  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final settings = await _repository.getSettings();
      state = state.copyWith(settings: settings, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load settings: $e',
      );
    }
  }

  /// Update theme mode
  Future<void> updateThemeMode(ThemeMode mode) async {
    try {
      final updatedSettings = state.settings.copyWith(themeMode: mode);
      await _repository.saveSettings(updatedSettings);
      state = state.copyWith(settings: updatedSettings);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update theme: $e');
    }
  }

  /// Toggle notification
  Future<void> toggleNotification(bool enabled) async {
    try {
      final updatedSettings =
          state.settings.copyWith(notificationEnabled: enabled);
      await _repository.saveSettings(updatedSettings);
      state = state.copyWith(settings: updatedSettings);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update notification: $e');
    }
  }

  /// Update notification time
  Future<void> updateNotificationTime(TimeOfDay time) async {
    try {
      final updatedSettings = state.settings.copyWith(notificationTime: time);
      await _repository.saveSettings(updatedSettings);
      state = state.copyWith(settings: updatedSettings);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update notification time: $e');
    }
  }

  /// Update default activities
  Future<void> updateDefaultActivities(List<String> activities) async {
    try {
      final updatedSettings =
          state.settings.copyWith(defaultActivities: activities);
      await _repository.saveSettings(updatedSettings);
      state = state.copyWith(settings: updatedSettings);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update activities: $e');
    }
  }

  /// Reset to defaults
  Future<void> resetToDefaults() async {
    try {
      await _repository.resetToDefaults();
      await loadSettings();
    } catch (e) {
      state = state.copyWith(error: 'Failed to reset settings: $e');
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for SettingsNotifier
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repository);
});

/// Provider for current theme mode
final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsProvider);
  return settings.settings.themeMode;
});
