import 'package:hive/hive.dart';
import '../../domain/entities/mood_entry.dart';

part 'mood_entry_model.g.dart';

/// Hive model for mood entry
@HiveType(typeId: 0)
class MoodEntryModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  late int moodLevel;

  @HiveField(3)
  late String moodLabel;

  @HiveField(4)
  String? note;

  @HiveField(5)
  late List<String> activities;

  @HiveField(6)
  String? photoPath;

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  late DateTime updatedAt;

  MoodEntryModel({
    required this.id,
    required this.date,
    required this.moodLevel,
    required this.moodLabel,
    this.note,
    required this.activities,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert to domain entity
  MoodEntry toEntity() {
    return MoodEntry(
      id: id,
      date: date,
      moodLevel: moodLevel,
      moodLabel: moodLabel,
      note: note,
      activities: List<String>.from(activities),
      photoPath: photoPath,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Create from domain entity
  factory MoodEntryModel.fromEntity(MoodEntry entry) {
    return MoodEntryModel(
      id: entry.id,
      date: entry.date,
      moodLevel: entry.moodLevel,
      moodLabel: entry.moodLabel,
      note: entry.note,
      activities: List<String>.from(entry.activities),
      photoPath: entry.photoPath,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'moodLevel': moodLevel,
      'moodLabel': moodLabel,
      'note': note,
      'activities': activities,
      'photoPath': photoPath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory MoodEntryModel.fromJson(Map<String, dynamic> json) {
    return MoodEntryModel(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      moodLevel: json['moodLevel'] as int,
      moodLabel: json['moodLabel'] as String,
      note: json['note'] as String?,
      activities: List<String>.from(json['activities'] as List),
      photoPath: json['photoPath'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
