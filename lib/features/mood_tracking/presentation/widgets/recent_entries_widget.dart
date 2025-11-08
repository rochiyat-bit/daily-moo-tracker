import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../providers/mood_provider.dart';

class RecentEntriesWidget extends ConsumerWidget {
  const RecentEntriesWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final moodState = ref.watch(moodEntriesProvider);

    final recentEntries = moodState.entries.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Entries',
              style: theme.textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/history');
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing12),
        if (recentEntries.isEmpty)
          const EmptyStateWidget(
            message: 'No entries yet',
            icon: Icons.inbox_outlined,
          )
        else
          ...recentEntries.map((entry) {
            final mood = MoodLevel.fromValue(entry.moodLevel);

            return Card(
              margin: const EdgeInsets.only(bottom: AppConstants.spacing12),
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/add-mood', arguments: entry);
                },
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusMedium),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: mood.color.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            mood.emoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mood.label,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: mood.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              DateTimeUtils.getRelativeDateString(entry.date),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
      ],
    );
  }
}
