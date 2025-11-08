import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/app_settings.dart';

part 'settings_model.g.dart';

/// Hive model for app settings
@HiveType(typeId: 1)
class SettingsModel extends HiveObject {
  @HiveField(0)
  late String themeMode;

  @HiveField(1)
  late bool notificationEnabled;

  @HiveField(2)
  late String notificationTime;

  @HiveField(3)
  late int firstDayOfWeek;

  @HiveField(4)
  late List<String> defaultActivities;

  SettingsModel({
    required this.themeMode,
    required this.notificationEnabled,
    required this.notificationTime,
    required this.firstDayOfWeek,
    required this.defaultActivities,
  });

  /// Convert to domain entity
  AppSettings toEntity() {
    final timeParts = notificationTime.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    return AppSettings(
      themeMode: _parseThemeMode(themeMode),
      notificationEnabled: notificationEnabled,
      notificationTime: TimeOfDay(hour: hour, minute: minute),
      firstDayOfWeek: firstDayOfWeek,
      defaultActivities: List<String>.from(defaultActivities),
    );
  }

  /// Create from domain entity
  factory SettingsModel.fromEntity(AppSettings settings) {
    return SettingsModel(
      themeMode: _themeModeToString(settings.themeMode),
      notificationEnabled: settings.notificationEnabled,
      notificationTime:
          '${settings.notificationTime.hour.toString().padLeft(2, '0')}:${settings.notificationTime.minute.toString().padLeft(2, '0')}',
      firstDayOfWeek: settings.firstDayOfWeek,
      defaultActivities: List<String>.from(settings.defaultActivities),
    );
  }

  /// Parse theme mode from string
  static ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Convert theme mode to string
  static String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode,
      'notificationEnabled': notificationEnabled,
      'notificationTime': notificationTime,
      'firstDayOfWeek': firstDayOfWeek,
      'defaultActivities': defaultActivities,
    };
  }

  /// Create from JSON
  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      themeMode: json['themeMode'] as String,
      notificationEnabled: json['notificationEnabled'] as bool,
      notificationTime: json['notificationTime'] as String,
      firstDayOfWeek: json['firstDayOfWeek'] as int,
      defaultActivities: List<String>.from(json['defaultActivities'] as List),
    );
  }
}
