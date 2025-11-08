import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../providers/mood_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moodState = ref.watch(moodEntriesProvider);

    // Filter entries based on search
    final filteredEntries = _searchQuery.isEmpty
        ? moodState.entries
        : moodState.entries
            .where((entry) =>
                entry.note?.toLowerCase().contains(_searchQuery.toLowerCase()) ==
                    true ||
                entry.moodLabel.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                entry.activities.any((activity) =>
                    activity.toLowerCase().contains(_searchQuery.toLowerCase())))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: _showExportDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search mood entries...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Entry List
          Expanded(
            child: filteredEntries.isEmpty
                ? EmptyStateWidget(
                    message: _searchQuery.isEmpty
                        ? 'No mood entries yet.\nStart tracking your mood today!'
                        : 'No entries found matching "$_searchQuery"',
                    icon: _searchQuery.isEmpty
                        ? Icons.mood_outlined
                        : Icons.search_off,
                    actionLabel: _searchQuery.isEmpty ? 'Add Mood' : null,
                    onActionPressed: _searchQuery.isEmpty
                        ? () => Navigator.pushNamed(context, '/add-mood')
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacing16,
                    ),
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = filteredEntries[index];
                      return _buildEntryCard(theme, entry);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(ThemeData theme, dynamic entry) {
    final mood = MoodLevel.fromValue(entry.moodLevel);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacing12),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/add-mood', arguments: entry);
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: mood.color.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        mood.emoji,
                        style: const TextStyle(fontSize: 24),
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
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: mood.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateTimeUtils.formatDateTime(entry.date),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),

              // Note
              if (entry.note != null && entry.note!.isNotEmpty) ...[
                const SizedBox(height: AppConstants.spacing12),
                Text(
                  entry.note!,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Activities
              if (entry.activities.isNotEmpty) ...[
                const SizedBox(height: AppConstants.spacing12),
                Wrap(
                  spacing: AppConstants.spacing8,
                  runSpacing: AppConstants.spacing8,
                  children: entry.activities.map<Widget>((activity) {
                    return Chip(
                      label: Text(
                        activity,
                        style: const TextStyle(fontSize: 12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacing8,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showExportDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Data'),
        content: const Text('Choose export format:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _exportData('json');
            },
            child: const Text('JSON'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _exportData('csv');
            },
            child: const Text('CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(String format) async {
    try {
      final notifier = ref.read(moodEntriesProvider.notifier);
      final data = format == 'json'
          ? await notifier.exportAsJson()
          : await notifier.exportAsCsv();

      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'mood_export_${DateTime.now().millisecondsSinceEpoch}.$format';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(data);

      // Share file
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Mood Tracker Data Export',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data exported successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
