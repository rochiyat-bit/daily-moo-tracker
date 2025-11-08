import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/mood_provider.dart';

class QuickStatsWidget extends ConsumerWidget {
  const QuickStatsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final moodState = ref.watch(moodEntriesProvider);
    final moodStreakAsync = ref.watch(moodStreakProvider);

    // Calculate average mood this month
    final thisMonthEntries = moodState.entries.where((entry) {
      final now = DateTime.now();
      final start = DateTimeUtils.startOfMonth(now);
      return entry.date.isAfter(start);
    }).toList();

    final averageMood = thisMonthEntries.isEmpty
        ? 0.0
        : thisMonthEntries.fold<int>(0, (sum, entry) => sum + entry.moodLevel) /
            thisMonthEntries.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppConstants.spacing12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.calendar_today,
                label: 'Total Entries',
                value: moodState.entries.length.toString(),
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: moodStreakAsync.when(
                data: (streak) => _buildStatCard(
                  context,
                  icon: Icons.local_fire_department,
                  label: 'Day Streak',
                  value: streak.toString(),
                  color: Colors.orange,
                ),
                loading: () => _buildStatCard(
                  context,
                  icon: Icons.local_fire_department,
                  label: 'Day Streak',
                  value: '-',
                  color: Colors.orange,
                ),
                error: (_, __) => _buildStatCard(
                  context,
                  icon: Icons.local_fire_department,
                  label: 'Day Streak',
                  value: '0',
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.trending_up,
                label: 'Avg This Month',
                value: averageMood.toStringAsFixed(1),
                color: Colors.green,
              ),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.event_available,
                label: 'This Month',
                value: thisMonthEntries.length.toString(),
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: AppConstants.spacing8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
