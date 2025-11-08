import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';
import '../providers/mood_provider.dart';
import '../widgets/mood_selector_widget.dart';
import '../widgets/week_summary_widget.dart';
import '../widgets/quick_stats_widget.dart';
import '../widgets/recent_entries_widget.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moodState = ref.watch(moodEntriesProvider);
    final todayEntry = ref
        .read(moodEntriesProvider.notifier)
        .getEntryForDate(DateTime.now());

    if (moodState.isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Loading your mood data...'),
      );
    }

    if (moodState.error != null) {
      return Scaffold(
        body: ErrorDisplayWidget(
          message: moodState.error!,
          onRetry: () {
            ref.read(moodEntriesProvider.notifier).loadEntries();
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Mood Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(moodEntriesProvider.notifier).loadEntries();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Header
              _buildDateHeader(theme),
              const SizedBox(height: AppConstants.spacing24),

              // Today's Mood Section
              _buildTodayMoodSection(theme, todayEntry),
              const SizedBox(height: AppConstants.spacing24),

              // Quick Stats
              const QuickStatsWidget(),
              const SizedBox(height: AppConstants.spacing24),

              // Week Summary
              const WeekSummaryWidget(),
              const SizedBox(height: AppConstants.spacing24),

              // Recent Entries
              const RecentEntriesWidget(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/add-mood',
            arguments: todayEntry,
          );
        },
        icon: Icon(todayEntry == null ? Icons.add : Icons.edit),
        label: Text(todayEntry == null ? 'Log Mood' : 'Edit Mood'),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushNamed(context, '/calendar');
              break;
            case 2:
              Navigator.pushNamed(context, '/statistics');
              break;
            case 3:
              Navigator.pushNamed(context, '/history');
              break;
          }
        },
      ),
    );
  }

  Widget _buildDateHeader(ThemeData theme) {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateTimeUtils.formatDateLong(now),
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: AppConstants.spacing4),
        Text(
          'How are you feeling today?',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildTodayMoodSection(ThemeData theme, dynamic todayEntry) {
    if (todayEntry == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            children: [
              Text(
                'Log your mood for today',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing16),
              MoodSelectorWidget(
                onMoodSelected: (mood) {
                  Navigator.pushNamed(
                    context,
                    '/add-mood',
                    arguments: {'selectedMood': mood},
                  );
                },
              ),
            ],
          ),
        ),
      );
    } else {
      final mood = MoodLevel.fromValue(todayEntry.moodLevel);
      return Card(
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(context, '/add-mood', arguments: todayEntry);
          },
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: mood.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      mood.emoji,
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacing16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's Mood",
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppConstants.spacing4),
                      Text(
                        mood.label,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: mood.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (todayEntry.note != null &&
                          todayEntry.note!.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.spacing4),
                        Text(
                          todayEntry.note!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      );
    }
  }
}
