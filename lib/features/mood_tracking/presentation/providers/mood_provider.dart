import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/mood_entry.dart';
import '../../domain/repositories/mood_repository.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/repositories/mood_repository_impl.dart';

/// Provider for LocalDataSource
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSource();
});

/// Provider for MoodRepository
final moodRepositoryProvider = Provider<MoodRepository>((ref) {
  final localDataSource = ref.watch(localDataSourceProvider);
  return MoodRepositoryImpl(localDataSource);
});

/// State for mood entries
class MoodEntriesState {
  final List<MoodEntry> entries;
  final bool isLoading;
  final String? error;

  const MoodEntriesState({
    this.entries = const [],
    this.isLoading = false,
    this.error,
  });

  MoodEntriesState copyWith({
    List<MoodEntry>? entries,
    bool? isLoading,
    String? error,
  }) {
    return MoodEntriesState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// StateNotifier for managing mood entries
class MoodEntriesNotifier extends StateNotifier<MoodEntriesState> {
  final MoodRepository _repository;

  MoodEntriesNotifier(this._repository) : super(const MoodEntriesState()) {
    loadEntries();
  }

  /// Load all mood entries
  Future<void> loadEntries() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final entries = await _repository.getAllEntries();
      state = state.copyWith(entries: entries, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load entries: $e',
      );
    }
  }

  /// Add new mood entry
  Future<void> addEntry(MoodEntry entry) async {
    try {
      await _repository.addEntry(entry);
      await loadEntries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to add entry: $e');
    }
  }

  /// Update existing mood entry
  Future<void> updateEntry(MoodEntry entry) async {
    try {
      await _repository.updateEntry(entry);
      await loadEntries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to update entry: $e');
    }
  }

  /// Delete mood entry
  Future<void> deleteEntry(String id) async {
    try {
      await _repository.deleteEntry(id);
      await loadEntries();
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete entry: $e');
    }
  }

  /// Get entry for specific date
  MoodEntry? getEntryForDate(DateTime date) {
    return state.entries.firstWhere(
      (entry) =>
          entry.date.year == date.year &&
          entry.date.month == date.month &&
          entry.date.day == date.day,
      orElse: () => const MoodEntry(
        id: '',
        date: null as DateTime,
        moodLevel: 0,
        moodLabel: '',
        activities: [],
        createdAt: null as DateTime,
        updatedAt: null as DateTime,
      ),
    ).id.isEmpty
        ? null
        : state.entries.firstWhere(
            (entry) =>
                entry.date.year == date.year &&
                entry.date.month == date.month &&
                entry.date.day == date.day,
          );
  }

  /// Get entries for current week
  Future<List<MoodEntry>> getEntriesThisWeek() async {
    try {
      return await _repository.getEntriesThisWeek();
    } catch (e) {
      state = state.copyWith(error: 'Failed to load weekly entries: $e');
      return [];
    }
  }

  /// Get entries for current month
  Future<List<MoodEntry>> getEntriesThisMonth() async {
    try {
      return await _repository.getEntriesThisMonth();
    } catch (e) {
      state = state.copyWith(error: 'Failed to load monthly entries: $e');
      return [];
    }
  }

  /// Get entries in date range
  Future<List<MoodEntry>> getEntriesInRange(
      DateTime start, DateTime end) async {
    try {
      return await _repository.getEntriesInRange(start, end);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load entries in range: $e');
      return [];
    }
  }

  /// Get average mood
  Future<double> getAverageMood(DateTime start, DateTime end) async {
    try {
      return await _repository.getAverageMood(start, end);
    } catch (e) {
      state = state.copyWith(error: 'Failed to calculate average mood: $e');
      return 0.0;
    }
  }

  /// Get mood streak
  Future<int> getMoodStreak() async {
    try {
      return await _repository.getMoodStreak();
    } catch (e) {
      state = state.copyWith(error: 'Failed to calculate mood streak: $e');
      return 0;
    }
  }

  /// Search entries
  Future<List<MoodEntry>> searchEntries(String query) async {
    try {
      return await _repository.searchEntries(query);
    } catch (e) {
      state = state.copyWith(error: 'Failed to search entries: $e');
      return [];
    }
  }

  /// Export as JSON
  Future<String> exportAsJson() async {
    try {
      return await _repository.exportAsJson();
    } catch (e) {
      state = state.copyWith(error: 'Failed to export as JSON: $e');
      return '';
    }
  }

  /// Export as CSV
  Future<String> exportAsCsv() async {
    try {
      return await _repository.exportAsCsv();
    } catch (e) {
      state = state.copyWith(error: 'Failed to export as CSV: $e');
      return '';
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for MoodEntriesNotifier
final moodEntriesProvider =
    StateNotifierProvider<MoodEntriesNotifier, MoodEntriesState>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return MoodEntriesNotifier(repository);
});

/// Provider for mood streak
final moodStreakProvider = FutureProvider<int>((ref) async {
  final notifier = ref.watch(moodEntriesProvider.notifier);
  return notifier.getMoodStreak();
});

/// Provider for entry count
final entryCountProvider = Provider<int>((ref) {
  final state = ref.watch(moodEntriesProvider);
  return state.entries.length;
});
