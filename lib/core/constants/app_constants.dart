/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Daily Mood Tracker';
  static const String appVersion = '1.0.0';

  // Database
  static const String moodBoxName = 'mood_entries';
  static const String settingsBoxName = 'settings';

  // Limits
  static const int maxNoteLength = 500;
  static const int maxActivitiesPerEntry = 10;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Spacing (8dp grid system)
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  // Default Activities
  static const List<String> defaultActivities = [
    'Work',
    'Family',
    'Health',
    'Social',
    'Exercise',
    'Hobbies',
    'Rest',
    'Entertainment',
  ];

  // Notification
  static const String notificationChannelId = 'mood_reminder';
  static const String notificationChannelName = 'Mood Reminders';
  static const String notificationChannelDescription =
      'Daily reminders to log your mood';
}
