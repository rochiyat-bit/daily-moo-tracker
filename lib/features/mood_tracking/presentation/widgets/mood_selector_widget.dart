import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';

class MoodSelectorWidget extends StatelessWidget {
  final MoodLevel? selectedMood;
  final Function(MoodLevel) onMoodSelected;

  const MoodSelectorWidget({
    super.key,
    this.selectedMood,
    required this.onMoodSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: MoodLevel.values.map((mood) {
        final isSelected = selectedMood == mood;

        return GestureDetector(
          onTap: () => onMoodSelected(mood),
          child: AnimatedContainer(
            duration: AppConstants.mediumAnimationDuration,
            curve: Curves.easeInOut,
            padding: const EdgeInsets.all(AppConstants.spacing12),
            decoration: BoxDecoration(
              color: isSelected
                  ? mood.color.withOpacity(0.2)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected ? mood.color : Colors.transparent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mood.emoji,
                  style: TextStyle(
                    fontSize: isSelected ? 36 : 32,
                  ),
                ),
                const SizedBox(height: AppConstants.spacing4),
                Text(
                  mood.label.split(' ').last,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? mood.color : null,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
