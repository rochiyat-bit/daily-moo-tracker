import 'package:equatable/equatable.dart';

/// Domain entity for mood entry
class MoodEntry extends Equatable {
  final String id;
  final DateTime date;
  final int moodLevel;
  final String moodLabel;
  final String? note;
  final List<String> activities;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MoodEntry({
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

  /// Create a copy with updated fields
  MoodEntry copyWith({
    String? id,
    DateTime? date,
    int? moodLevel,
    String? moodLabel,
    String? note,
    List<String>? activities,
    String? photoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      moodLevel: moodLevel ?? this.moodLevel,
      moodLabel: moodLabel ?? this.moodLabel,
      note: note ?? this.note,
      activities: activities ?? this.activities,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        date,
        moodLevel,
        moodLabel,
        note,
        activities,
        photoPath,
        createdAt,
        updatedAt,
      ];
}
