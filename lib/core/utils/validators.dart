import '../constants/app_constants.dart';

/// Input validation utilities
class Validators {
  Validators._();

  /// Validate note length
  static String? validateNote(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Note is optional
    }

    if (value.length > AppConstants.maxNoteLength) {
      return 'Note must be less than ${AppConstants.maxNoteLength} characters';
    }

    return null;
  }

  /// Validate activity name
  static String? validateActivity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Activity name cannot be empty';
    }

    if (value.length > 50) {
      return 'Activity name must be less than 50 characters';
    }

    return null;
  }

  /// Validate activities list
  static String? validateActivities(List<String> activities) {
    if (activities.isEmpty) {
      return null; // Activities are optional
    }

    if (activities.length > AppConstants.maxActivitiesPerEntry) {
      return 'Maximum ${AppConstants.maxActivitiesPerEntry} activities allowed';
    }

    return null;
  }

  /// Validate notification time format (HH:mm)
  static String? validateTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Time cannot be empty';
    }

    final timeParts = value.split(':');
    if (timeParts.length != 2) {
      return 'Invalid time format. Use HH:mm';
    }

    final hour = int.tryParse(timeParts[0]);
    final minute = int.tryParse(timeParts[1]);

    if (hour == null || minute == null) {
      return 'Invalid time format. Use HH:mm';
    }

    if (hour < 0 || hour > 23) {
      return 'Hour must be between 0 and 23';
    }

    if (minute < 0 || minute > 59) {
      return 'Minute must be between 0 and 59';
    }

    return null;
  }

  /// Sanitize input string
  static String sanitizeInput(String input) {
    return input.trim();
  }

  /// Check if string is empty or whitespace only
  static bool isEmptyOrWhitespace(String? value) {
    return value == null || value.trim().isEmpty;
  }
}
