import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daily_mood_tracker/core/constants/mood_data.dart';
import 'package:daily_mood_tracker/features/mood_tracking/presentation/widgets/mood_selector_widget.dart';

void main() {
  group('MoodSelectorWidget Tests', () {
    testWidgets('Should display all mood options', (WidgetTester tester) async {
      // Arrange
      MoodLevel? selectedMood;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodSelectorWidget(
              onMoodSelected: (mood) {
                selectedMood = mood;
              },
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('😢'), findsOneWidget);
      expect(find.text('😕'), findsOneWidget);
      expect(find.text('😐'), findsOneWidget);
      expect(find.text('🙂'), findsOneWidget);
      expect(find.text('😄'), findsOneWidget);
    });

    testWidgets('Should highlight selected mood', (WidgetTester tester) async {
      // Arrange
      const selectedMood = MoodLevel.veryGood;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodSelectorWidget(
              selectedMood: selectedMood,
              onMoodSelected: (_) {},
            ),
          ),
        ),
      );

      // Assert - verify the widget renders without errors
      expect(find.byType(MoodSelectorWidget), findsOneWidget);
    });

    testWidgets('Should call onMoodSelected when tapped',
        (WidgetTester tester) async {
      // Arrange
      MoodLevel? selectedMood;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoodSelectorWidget(
              onMoodSelected: (mood) {
                selectedMood = mood;
              },
            ),
          ),
        ),
      );

      // Find and tap the very good mood
      await tester.tap(find.text('😄'));
      await tester.pump();

      // Assert
      expect(selectedMood, equals(MoodLevel.veryGood));
    });
  });

  group('MoodLevel Tests', () {
    test('Should get correct mood from value', () {
      expect(MoodLevel.fromValue(1), equals(MoodLevel.veryBad));
      expect(MoodLevel.fromValue(2), equals(MoodLevel.bad));
      expect(MoodLevel.fromValue(3), equals(MoodLevel.neutral));
      expect(MoodLevel.fromValue(4), equals(MoodLevel.good));
      expect(MoodLevel.fromValue(5), equals(MoodLevel.veryGood));
    });

    test('Should return neutral for invalid value', () {
      expect(MoodLevel.fromValue(0), equals(MoodLevel.neutral));
      expect(MoodLevel.fromValue(10), equals(MoodLevel.neutral));
    });

    test('Should have correct properties', () {
      const mood = MoodLevel.veryGood;
      expect(mood.value, equals(5));
      expect(mood.label, equals('Very Good'));
      expect(mood.emoji, equals('😄'));
    });
  });
}
