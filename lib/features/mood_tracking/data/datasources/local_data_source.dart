import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/mood_entry_model.dart';
import '../models/settings_model.dart';

/// Local data source using Hive
class LocalDataSource {
  late Box<MoodEntryModel> _moodBox;
  late Box<SettingsModel> _settingsBox;

  /// Initialize Hive boxes
  Future<void> init() async {
    try {
      _moodBox = await Hive.openBox<MoodEntryModel>(AppConstants.moodBoxName);
      _settingsBox =
          await Hive.openBox<SettingsModel>(AppConstants.settingsBoxName);
    } catch (e) {
      throw Exception('Failed to initialize local database: $e');
    }
  }

  // ========== Mood Entry Operations ==========

  /// Get all mood entries
  List<MoodEntryModel> getAllMoodEntries() {
    try {
      return _moodBox.values.toList();
    } catch (e) {
      throw Exception('Failed to get mood entries: $e');
    }
  }

  /// Get mood entry by ID
  MoodEntryModel? getMoodEntryById(String id) {
    try {
      return _moodBox.values.firstWhere(
        (entry) => entry.id == id,
        orElse: () => throw Exception('Entry not found'),
      );
    } catch (e) {
      return null;
    }
  }

  /// Add mood entry
  Future<void> addMoodEntry(MoodEntryModel entry) async {
    try {
      await _moodBox.put(entry.id, entry);
    } catch (e) {
      throw Exception('Failed to add mood entry: $e');
    }
  }

  /// Update mood entry
  Future<void> updateMoodEntry(MoodEntryModel entry) async {
    try {
      await _moodBox.put(entry.id, entry);
    } catch (e) {
      throw Exception('Failed to update mood entry: $e');
    }
  }

  /// Delete mood entry
  Future<void> deleteMoodEntry(String id) async {
    try {
      await _moodBox.delete(id);
    } catch (e) {
      throw Exception('Failed to delete mood entry: $e');
    }
  }

  /// Delete all mood entries
  Future<void> deleteAllMoodEntries() async {
    try {
      await _moodBox.clear();
    } catch (e) {
      throw Exception('Failed to delete all mood entries: $e');
    }
  }

  /// Get mood entries in date range
  List<MoodEntryModel> getMoodEntriesInRange(DateTime start, DateTime end) {
    try {
      return _moodBox.values
          .where((entry) =>
              entry.date.isAfter(start.subtract(const Duration(days: 1))) &&
              entry.date.isBefore(end.add(const Duration(days: 1))))
          .toList();
    } catch (e) {
      throw Exception('Failed to get mood entries in range: $e');
    }
  }

  /// Search mood entries
  List<MoodEntryModel> searchMoodEntries(String query) {
    try {
      final lowerQuery = query.toLowerCase();
      return _moodBox.values
          .where((entry) =>
              entry.note?.toLowerCase().contains(lowerQuery) == true ||
              entry.moodLabel.toLowerCase().contains(lowerQuery) ||
              entry.activities.any(
                  (activity) => activity.toLowerCase().contains(lowerQuery)))
          .toList();
    } catch (e) {
      throw Exception('Failed to search mood entries: $e');
    }
  }

  /// Export mood entries as JSON
  String exportMoodEntriesAsJson() {
    try {
      final entries = _moodBox.values.map((e) => e.toJson()).toList();
      return jsonEncode(entries);
    } catch (e) {
      throw Exception('Failed to export mood entries: $e');
    }
  }

  /// Export mood entries as CSV
  String exportMoodEntriesAsCsv() {
    try {
      final buffer = StringBuffer();
      buffer.writeln('Date,Mood Level,Mood Label,Note,Activities,Photo Path');

      for (final entry in _moodBox.values) {
        buffer.writeln(
          '${entry.date.toIso8601String()},${entry.moodLevel},"${entry.moodLabel}","${entry.note ?? ''}","${entry.activities.join(';')}","${entry.photoPath ?? ''}"',
        );
      }

      return buffer.toString();
    } catch (e) {
      throw Exception('Failed to export mood entries as CSV: $e');
    }
  }

  /// Import mood entries from JSON
  Future<void> importMoodEntriesFromJson(String jsonData) async {
    try {
      final List<dynamic> data = jsonDecode(jsonData);
      for (final item in data) {
        final entry = MoodEntryModel.fromJson(item);
        await _moodBox.put(entry.id, entry);
      }
    } catch (e) {
      throw Exception('Failed to import mood entries: $e');
    }
  }

  // ========== Settings Operations ==========

  /// Get settings
  SettingsModel? getSettings() {
    try {
      return _settingsBox.get('app_settings');
    } catch (e) {
      throw Exception('Failed to get settings: $e');
    }
  }

  /// Save settings
  Future<void> saveSettings(SettingsModel settings) async {
    try {
      await _settingsBox.put('app_settings', settings);
    } catch (e) {
      throw Exception('Failed to save settings: $e');
    }
  }

  /// Watch settings changes
  Stream<SettingsModel?> watchSettings() {
    try {
      return _settingsBox.watch(key: 'app_settings').map((event) {
        return event.value as SettingsModel?;
      });
    } catch (e) {
      throw Exception('Failed to watch settings: $e');
    }
  }

  /// Close all boxes
  Future<void> close() async {
    await _moodBox.close();
    await _settingsBox.close();
  }
}
