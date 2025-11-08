import '../entities/mood_entry.dart';

/// Abstract repository interface for mood entries
abstract class MoodRepository {
  /// Get all mood entries
  Future<List<MoodEntry>> getAllEntries();

  /// Get mood entry by ID
  Future<MoodEntry?> getEntryById(String id);

  /// Get mood entries for a specific date
  Future<MoodEntry?> getEntryByDate(DateTime date);

  /// Get mood entries in date range
  Future<List<MoodEntry>> getEntriesInRange(DateTime start, DateTime end);

  /// Get entries for current week
  Future<List<MoodEntry>> getEntriesThisWeek();

  /// Get entries for current month
  Future<List<MoodEntry>> getEntriesThisMonth();

  /// Add new mood entry
  Future<void> addEntry(MoodEntry entry);

  /// Update existing mood entry
  Future<void> updateEntry(MoodEntry entry);

  /// Delete mood entry
  Future<void> deleteEntry(String id);

  /// Delete all entries
  Future<void> deleteAllEntries();

  /// Get total entry count
  Future<int> getEntryCount();

  /// Get average mood for date range
  Future<double> getAverageMood(DateTime start, DateTime end);

  /// Get mood streak (consecutive days with entries)
  Future<int> getMoodStreak();

  /// Search entries by note content
  Future<List<MoodEntry>> searchEntries(String query);

  /// Get entries by activity
  Future<List<MoodEntry>> getEntriesByActivity(String activity);

  /// Export entries as JSON
  Future<String> exportAsJson();

  /// Export entries as CSV
  Future<String> exportAsCsv();

  /// Import entries from JSON
  Future<void> importFromJson(String jsonData);
}
