import 'package:flutter_test/flutter_test.dart';
import 'package:daily_mood_tracker/features/mood_tracking/domain/entities/mood_entry.dart';
import 'package:daily_mood_tracker/features/mood_tracking/data/repositories/mood_repository_impl.dart';
import 'package:daily_mood_tracker/features/mood_tracking/data/datasources/local_data_source.dart';

void main() {
  group('MoodRepository Tests', () {
    late MoodRepositoryImpl repository;
    late LocalDataSource dataSource;

    setUp(() async {
      // Initialize data source for testing
      dataSource = LocalDataSource();
      await dataSource.init();
      repository = MoodRepositoryImpl(dataSource);
    });

    test('Should add mood entry successfully', () async {
      // Arrange
      final entry = MoodEntry(
        id: 'test-id-1',
        date: DateTime.now(),
        moodLevel: 5,
        moodLabel: 'Very Good',
        note: 'Great day!',
        activities: ['Work', 'Exercise'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Act
      await repository.addEntry(entry);
      final retrievedEntry = await repository.getEntryById('test-id-1');

      // Assert
      expect(retrievedEntry, isNotNull);
      expect(retrievedEntry?.moodLevel, equals(5));
      expect(retrievedEntry?.moodLabel, equals('Very Good'));
    });

    test('Should get all entries', () async {
      // Arrange
      await repository.deleteAllEntries();
      final entry1 = MoodEntry(
        id: 'test-id-1',
        date: DateTime.now(),
        moodLevel: 5,
        moodLabel: 'Very Good',
        activities: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final entry2 = MoodEntry(
        id: 'test-id-2',
        date: DateTime.now().subtract(const Duration(days: 1)),
        moodLevel: 3,
        moodLabel: 'Neutral',
        activities: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Act
      await repository.addEntry(entry1);
      await repository.addEntry(entry2);
      final entries = await repository.getAllEntries();

      // Assert
      expect(entries.length, equals(2));
    });

    test('Should update mood entry', () async {
      // Arrange
      final entry = MoodEntry(
        id: 'test-id-update',
        date: DateTime.now(),
        moodLevel: 3,
        moodLabel: 'Neutral',
        activities: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await repository.addEntry(entry);

      // Act
      final updatedEntry = entry.copyWith(
        moodLevel: 5,
        moodLabel: 'Very Good',
        note: 'Updated note',
      );
      await repository.updateEntry(updatedEntry);
      final retrieved = await repository.getEntryById('test-id-update');

      // Assert
      expect(retrieved?.moodLevel, equals(5));
      expect(retrieved?.note, equals('Updated note'));
    });

    test('Should delete mood entry', () async {
      // Arrange
      final entry = MoodEntry(
        id: 'test-id-delete',
        date: DateTime.now(),
        moodLevel: 3,
        moodLabel: 'Neutral',
        activities: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await repository.addEntry(entry);

      // Act
      await repository.deleteEntry('test-id-delete');
      final retrieved = await repository.getEntryById('test-id-delete');

      // Assert
      expect(retrieved, isNull);
    });

    test('Should calculate average mood correctly', () async {
      // Arrange
      await repository.deleteAllEntries();
      final startDate = DateTime.now().subtract(const Duration(days: 7));
      final endDate = DateTime.now();

      await repository.addEntry(MoodEntry(
        id: 'avg-1',
        date: DateTime.now(),
        moodLevel: 5,
        moodLabel: 'Very Good',
        activities: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      await repository.addEntry(MoodEntry(
        id: 'avg-2',
        date: DateTime.now().subtract(const Duration(days: 1)),
        moodLevel: 3,
        moodLabel: 'Neutral',
        activities: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      // Act
      final average = await repository.getAverageMood(startDate, endDate);

      // Assert
      expect(average, equals(4.0));
    });
  });
}
