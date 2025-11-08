import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Domain entity for app settings
class AppSettings extends Equatable {
  final ThemeMode themeMode;
  final bool notificationEnabled;
  final TimeOfDay notificationTime;
  final int firstDayOfWeek;
  final List<String> defaultActivities;

  const AppSettings({
    required this.themeMode,
    required this.notificationEnabled,
    required this.notificationTime,
    required this.firstDayOfWeek,
    required this.defaultActivities,
  });

  /// Default settings
  factory AppSettings.defaultSettings() {
    return const AppSettings(
      themeMode: ThemeMode.system,
      notificationEnabled: true,
      notificationTime: TimeOfDay(hour: 20, minute: 0),
      firstDayOfWeek: DateTime.monday,
      defaultActivities: [
        'Work',
        'Family',
        'Health',
        'Social',
        'Exercise',
        'Hobbies',
        'Rest',
        'Entertainment',
      ],
    );
  }

  /// Create a copy with updated fields
  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationEnabled,
    TimeOfDay? notificationTime,
    int? firstDayOfWeek,
    List<String>? defaultActivities,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
      firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
      defaultActivities: defaultActivities ?? this.defaultActivities,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        notificationEnabled,
        notificationTime,
        firstDayOfWeek,
        defaultActivities,
      ];
}
