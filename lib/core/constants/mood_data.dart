import 'package:flutter/material.dart';

/// Mood level enumeration
enum MoodLevel {
  veryBad(1, 'Very Bad', '😢', Color(0xFFEF5350)),
  bad(2, 'Bad', '😕', Color(0xFFFF9800)),
  neutral(3, 'Neutral', '😐', Color(0xFFFFC107)),
  good(4, 'Good', '🙂', Color(0xFF8BC34A)),
  veryGood(5, 'Very Good', '😄', Color(0xFF4CAF50));

  const MoodLevel(this.value, this.label, this.emoji, this.color);

  final int value;
  final String label;
  final String emoji;
  final Color color;

  /// Get mood level from integer value
  static MoodLevel fromValue(int value) {
    return MoodLevel.values.firstWhere(
      (mood) => mood.value == value,
      orElse: () => MoodLevel.neutral,
    );
  }

  /// Get color with opacity
  Color getColorWithOpacity(double opacity) {
    return color.withOpacity(opacity);
  }
}

/// Motivational quotes for different moods
class MoodQuotes {
  MoodQuotes._();

  static const Map<MoodLevel, List<String>> quotes = {
    MoodLevel.veryBad: [
      "Tomorrow is a new day with new possibilities.",
      "Every storm runs out of rain. This too shall pass.",
      "You are stronger than you think.",
      "It's okay to not be okay sometimes.",
    ],
    MoodLevel.bad: [
      "Small steps forward are still progress.",
      "Be kind to yourself today.",
      "This feeling is temporary.",
      "You've overcome difficult days before.",
    ],
    MoodLevel.neutral: [
      "Balance is the key to well-being.",
      "Every day is a fresh start.",
      "Peace comes from within.",
      "Embrace the journey.",
    ],
    MoodLevel.good: [
      "Keep up the positive energy!",
      "Your smile is contagious!",
      "Great things are happening!",
      "You're doing amazing!",
    ],
    MoodLevel.veryGood: [
      "What a wonderful day!",
      "Your positivity is inspiring!",
      "Celebrate this moment!",
      "You're radiating happiness!",
    ],
  };

  static String getRandomQuote(MoodLevel mood) {
    final moodQuotes = quotes[mood] ?? quotes[MoodLevel.neutral]!;
    return moodQuotes[DateTime.now().millisecond % moodQuotes.length];
  }
}
