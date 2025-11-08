import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/mood_provider.dart';

class WeekSummaryWidget extends ConsumerWidget {
  const WeekSummaryWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final moodState = ref.watch(moodEntriesProvider);

    final now = DateTime.now();
    final weekDates = DateTimeUtils.getDatesInWeek(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'This Week',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppConstants.spacing12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: weekDates.map((date) {
                final entry = ref
                    .read(moodEntriesProvider.notifier)
                    .getEntryForDate(date);

                return _buildDayColumn(
                  context,
                  date,
                  entry,
                  DateTimeUtils.isToday(date),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayColumn(
    BuildContext context,
    DateTime date,
    dynamic entry,
    bool isToday,
  ) {
    final theme = Theme.of(context);
    final isFuture = date.isAfter(DateTime.now());

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateTimeUtils.getShortDayName(date).substring(0, 1),
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: isToday ? FontWeight.bold : null,
            color: isToday ? theme.colorScheme.primary : null,
          ),
        ),
        const SizedBox(height: AppConstants.spacing8),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: entry != null
                ? MoodLevel.fromValue(entry.moodLevel).color.withOpacity(0.2)
                : isFuture
                    ? Colors.transparent
                    : theme.colorScheme.surface,
            border: isToday
                ? Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  )
                : Border.all(
                    color: theme.dividerColor,
                    width: 1,
                  ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: entry != null
                ? Text(
                    MoodLevel.fromValue(entry.moodLevel).emoji,
                    style: const TextStyle(fontSize: 18),
                  )
                : Text(
                    date.day.toString(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isFuture
                          ? theme.textTheme.bodySmall?.color?.withOpacity(0.3)
                          : theme.textTheme.bodySmall?.color,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
