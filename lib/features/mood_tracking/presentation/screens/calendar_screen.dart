import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/mood_provider.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moodState = ref.watch(moodEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Calendar'),
      ),
      body: Column(
        children: [
          // Month Selector
          _buildMonthSelector(theme),
          const Divider(height: 1),

          // Calendar Grid
          Expanded(
            child: _buildCalendarGrid(theme, moodState.entries),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month - 1,
                );
              });
            },
          ),
          Text(
            '${DateTimeUtils.getMonthName(_selectedMonth.month)} ${_selectedMonth.year}',
            style: theme.textTheme.titleLarge,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              // Don't go beyond current month
              final nextMonth = DateTime(
                _selectedMonth.year,
                _selectedMonth.month + 1,
              );
              if (nextMonth.isBefore(DateTime.now()) ||
                  nextMonth.month == DateTime.now().month) {
                setState(() {
                  _selectedMonth = nextMonth;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(ThemeData theme, List entries) {
    final daysInMonth = DateTimeUtils.getDatesInMonth(_selectedMonth);
    final firstDayWeekday = daysInMonth.first.weekday;

    return GridView.builder(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.8,
        crossAxisSpacing: AppConstants.spacing8,
        mainAxisSpacing: AppConstants.spacing8,
      ),
      itemCount: 7 + (firstDayWeekday - 1) + daysInMonth.length,
      itemBuilder: (context, index) {
        // Day headers (Mon, Tue, etc.)
        if (index < 7) {
          final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          return Center(
            child: Text(
              dayNames[index],
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }

        // Empty cells before first day of month
        final dayIndex = index - 7 - (firstDayWeekday - 1);
        if (dayIndex < 0) {
          return const SizedBox();
        }

        // Actual days
        if (dayIndex < daysInMonth.length) {
          final date = daysInMonth[dayIndex];
          final entry = ref
              .read(moodEntriesProvider.notifier)
              .getEntryForDate(date);

          return _buildDayCell(theme, date, entry);
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildDayCell(ThemeData theme, DateTime date, dynamic entry) {
    final isToday = DateTimeUtils.isToday(date);
    final isFuture = date.isAfter(DateTime.now());

    return InkWell(
      onTap: isFuture
          ? null
          : () {
              Navigator.pushNamed(
                context,
                '/add-mood',
                arguments: entry,
              );
            },
      borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      child: Container(
        decoration: BoxDecoration(
          color: entry != null
              ? MoodLevel.fromValue(entry.moodLevel).color.withOpacity(0.2)
              : null,
          border: isToday
              ? Border.all(
                  color: theme.colorScheme.primary,
                  width: 2,
                )
              : null,
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              date.day.toString(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isToday ? FontWeight.bold : null,
                color: isFuture
                    ? theme.textTheme.bodySmall?.color
                    : null,
              ),
            ),
            if (entry != null) ...[
              const SizedBox(height: AppConstants.spacing4),
              Text(
                MoodLevel.fromValue(entry.moodLevel).emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
