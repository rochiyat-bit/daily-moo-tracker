import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/mood_provider.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String _selectedPeriod = 'Week';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            _buildPeriodSelector(theme),
            const SizedBox(height: AppConstants.spacing24),

            // Mood Trend Chart
            Text(
              'Mood Trend',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacing16),
            _buildMoodTrendChart(),
            const SizedBox(height: AppConstants.spacing32),

            // Mood Distribution
            Text(
              'Mood Distribution',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacing16),
            _buildMoodDistribution(),
            const SizedBox(height: AppConstants.spacing32),

            // Activity Correlation
            Text(
              'Activity Correlation',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacing16),
            _buildActivityCorrelation(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Week', label: Text('Week')),
              ButtonSegment(value: 'Month', label: Text('Month')),
              ButtonSegment(value: 'Year', label: Text('Year')),
            ],
            selected: {_selectedPeriod},
            onSelectionChanged: (Set<String> selection) {
              setState(() {
                _selectedPeriod = selection.first;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMoodTrendChart() {
    final moodState = ref.watch(moodEntriesProvider);
    final entries = _getEntriesForPeriod(moodState.entries);

    if (entries.isEmpty) {
      return _buildEmptyChart('No data available for this period');
    }

    // Sort entries by date
    entries.sort((a, b) => a.date.compareTo(b.date));

    final spots = entries.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.moodLevel.toDouble(),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: SizedBox(
          height: 250,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 1,
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      if (value >= 1 && value <= 5) {
                        return Text(
                          MoodLevel.fromValue(value.toInt()).label,
                          style: const TextStyle(fontSize: 10),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: entries.length > 7 ? 2 : 1,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 &&
                          value.toInt() < entries.length) {
                        final date = entries[value.toInt()].date;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            DateTimeUtils.formatDateShort(date),
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minY: 0,
              maxY: 6,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: Theme.of(context).colorScheme.primary,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoodDistribution() {
    final moodState = ref.watch(moodEntriesProvider);
    final entries = _getEntriesForPeriod(moodState.entries);

    if (entries.isEmpty) {
      return _buildEmptyChart('No data available for this period');
    }

    // Count mood occurrences
    final moodCounts = <int, int>{};
    for (final entry in entries) {
      moodCounts[entry.moodLevel] = (moodCounts[entry.moodLevel] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          children: MoodLevel.values.map((mood) {
            final count = moodCounts[mood.value] ?? 0;
            final percentage = entries.isEmpty ? 0.0 : (count / entries.length);

            return Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacing8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        mood.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: AppConstants.spacing8),
                      Expanded(
                        child: Text(mood.label),
                      ),
                      Text('$count (${(percentage * 100).toStringAsFixed(0)}%)'),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing8),
                  LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(mood.color),
                    minHeight: 8,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildActivityCorrelation() {
    final moodState = ref.watch(moodEntriesProvider);
    final entries = _getEntriesForPeriod(moodState.entries);

    if (entries.isEmpty) {
      return _buildEmptyChart('No data available for this period');
    }

    // Calculate average mood per activity
    final activityMoods = <String, List<int>>{};
    for (final entry in entries) {
      for (final activity in entry.activities) {
        if (!activityMoods.containsKey(activity)) {
          activityMoods[activity] = [];
        }
        activityMoods[activity]!.add(entry.moodLevel);
      }
    }

    if (activityMoods.isEmpty) {
      return _buildEmptyChart('No activities logged in this period');
    }

    final activityAverages = activityMoods.map((activity, moods) {
      final average = moods.reduce((a, b) => a + b) / moods.length;
      return MapEntry(activity, average);
    });

    // Sort by average mood
    final sortedActivities = activityAverages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          children: sortedActivities.map((entry) {
            final mood = MoodLevel.fromValue(entry.value.round());
            return Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacing8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(entry.key),
                  ),
                  Text(
                    mood.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: AppConstants.spacing8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacing12,
                      vertical: AppConstants.spacing4,
                    ),
                    decoration: BoxDecoration(
                      color: mood.color.withOpacity(0.2),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusSmall),
                    ),
                    child: Text(
                      entry.value.toStringAsFixed(1),
                      style: TextStyle(
                        color: mood.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyChart(String message) {
    return Card(
      child: Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
        ),
      ),
    );
  }

  List _getEntriesForPeriod(List entries) {
    final now = DateTime.now();
    DateTime start;

    switch (_selectedPeriod) {
      case 'Week':
        start = DateTimeUtils.startOfWeek(now);
        break;
      case 'Month':
        start = DateTimeUtils.startOfMonth(now);
        break;
      case 'Year':
        start = DateTime(now.year, 1, 1);
        break;
      default:
        start = DateTimeUtils.startOfWeek(now);
    }

    return entries.where((entry) => entry.date.isAfter(start)).toList();
  }
}
