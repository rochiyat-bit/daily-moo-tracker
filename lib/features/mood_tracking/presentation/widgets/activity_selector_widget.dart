import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class ActivitySelectorWidget extends StatelessWidget {
  final List<String> availableActivities;
  final List<String> selectedActivities;
  final Function(List<String>) onActivitiesChanged;

  const ActivitySelectorWidget({
    super.key,
    required this.availableActivities,
    required this.selectedActivities,
    required this.onActivitiesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spacing8,
      runSpacing: AppConstants.spacing8,
      children: availableActivities.map((activity) {
        final isSelected = selectedActivities.contains(activity);

        return FilterChip(
          label: Text(activity),
          selected: isSelected,
          onSelected: (selected) {
            final newActivities = List<String>.from(selectedActivities);
            if (selected) {
              newActivities.add(activity);
            } else {
              newActivities.remove(activity);
            }
            onActivitiesChanged(newActivities);
          },
          selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          checkmarkColor: Theme.of(context).colorScheme.primary,
        );
      }).toList(),
    );
  }
}
