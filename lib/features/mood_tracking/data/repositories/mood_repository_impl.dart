import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/mood_entry.dart';
import '../../domain/repositories/mood_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/mood_entry_model.dart';

/// Implementation of MoodRepository
class MoodRepositoryImpl implements MoodRepository {
  final LocalDataSource _localDataSource;

  MoodRepositoryImpl(this._localDataSource);

  @override
  Future<List<MoodEntry>> getAllEntries() async {
    try {
      final models = _localDataSource.getAllMoodEntries();
      final entries = models.map((m) => m.toEntity()).toList();
      // Sort by date descending
      entries.sort((a, b) => b.date.compareTo(a.date));
      return entries;
    } catch (e) {
      throw Exception('Failed to get all entries: $e');
    }
  }

  @override
  Future<MoodEntry?> getEntryById(String id) async {
    try {
      final model = _localDataSource.getMoodEntryById(id);
      return model?.toEntity();
    } catch (e) {
      throw Exception('Failed to get entry by ID: $e');
    }
  }

  @override
  Future<MoodEntry?> getEntryByDate(DateTime date) async {
    try {
      final startOfDay = DateTimeUtils.startOfDay(date);
      final endOfDay = DateTimeUtils.endOfDay(date);
      final models =
          _localDataSource.getMoodEntriesInRange(startOfDay, endOfDay);

      if (models.isEmpty) return null;
      return models.first.toEntity();
    } catch (e) {
      throw Exception('Failed to get entry by date: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getEntriesInRange(
      DateTime start, DateTime end) async {
    try {
      final models = _localDataSource.getMoodEntriesInRange(start, end);
      final entries = models.map((m) => m.toEntity()).toList();
      entries.sort((a, b) => b.date.compareTo(a.date));
      return entries;
    } catch (e) {
      throw Exception('Failed to get entries in range: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getEntriesThisWeek() async {
    try {
      final now = DateTime.now();
      final start = DateTimeUtils.startOfWeek(now);
      final end = DateTimeUtils.endOfWeek(now);
      return getEntriesInRange(start, end);
    } catch (e) {
      throw Exception('Failed to get entries this week: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getEntriesThisMonth() async {
    try {
      final now = DateTime.now();
      final start = DateTimeUtils.startOfMonth(now);
      final end = DateTimeUtils.endOfMonth(now);
      return getEntriesInRange(start, end);
    } catch (e) {
      throw Exception('Failed to get entries this month: $e');
    }
  }

  @override
  Future<void> addEntry(MoodEntry entry) async {
    try {
      final model = MoodEntryModel.fromEntity(entry);
      await _localDataSource.addMoodEntry(model);
    } catch (e) {
      throw Exception('Failed to add entry: $e');
    }
  }

  @override
  Future<void> updateEntry(MoodEntry entry) async {
    try {
      final model = MoodEntryModel.fromEntity(entry);
      await _localDataSource.updateMoodEntry(model);
    } catch (e) {
      throw Exception('Failed to update entry: $e');
    }
  }

  @override
  Future<void> deleteEntry(String id) async {
    try {
      await _localDataSource.deleteMoodEntry(id);
    } catch (e) {
      throw Exception('Failed to delete entry: $e');
    }
  }

  @override
  Future<void> deleteAllEntries() async {
    try {
      await _localDataSource.deleteAllMoodEntries();
    } catch (e) {
      throw Exception('Failed to delete all entries: $e');
    }
  }

  @override
  Future<int> getEntryCount() async {
    try {
      final entries = await getAllEntries();
      return entries.length;
    } catch (e) {
      throw Exception('Failed to get entry count: $e');
    }
  }

  @override
  Future<double> getAverageMood(DateTime start, DateTime end) async {
    try {
      final entries = await getEntriesInRange(start, end);
      if (entries.isEmpty) return 0.0;

      final sum = entries.fold<int>(0, (sum, entry) => sum + entry.moodLevel);
      return sum / entries.length;
    } catch (e) {
      throw Exception('Failed to get average mood: $e');
    }
  }

  @override
  Future<int> getMoodStreak() async {
    try {
      final entries = await getAllEntries();
      if (entries.isEmpty) return 0;

      entries.sort((a, b) => b.date.compareTo(a.date));

      int streak = 0;
      DateTime currentDate = DateTime.now();

      for (final entry in entries) {
        if (DateTimeUtils.isSameDay(entry.date, currentDate)) {
          streak++;
          currentDate = currentDate.subtract(const Duration(days: 1));
        } else if (entry.date.isBefore(currentDate)) {
          break;
        }
      }

      return streak;
    } catch (e) {
      throw Exception('Failed to get mood streak: $e');
    }
  }

  @override
  Future<List<MoodEntry>> searchEntries(String query) async {
    try {
      final models = _localDataSource.searchMoodEntries(query);
      final entries = models.map((m) => m.toEntity()).toList();
      entries.sort((a, b) => b.date.compareTo(a.date));
      return entries;
    } catch (e) {
      throw Exception('Failed to search entries: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getEntriesByActivity(String activity) async {
    try {
      final allEntries = await getAllEntries();
      return allEntries
          .where((entry) => entry.activities.contains(activity))
          .toList();
    } catch (e) {
      throw Exception('Failed to get entries by activity: $e');
    }
  }

  @override
  Future<String> exportAsJson() async {
    try {
      return _localDataSource.exportMoodEntriesAsJson();
    } catch (e) {
      throw Exception('Failed to export as JSON: $e');
    }
  }

  @override
  Future<String> exportAsCsv() async {
    try {
      return _localDataSource.exportMoodEntriesAsCsv();
    } catch (e) {
      throw Exception('Failed to export as CSV: $e');
    }
  }

  @override
  Future<void> importFromJson(String jsonData) async {
    try {
      await _localDataSource.importMoodEntriesFromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to import from JSON: $e');
    }
  }
}
