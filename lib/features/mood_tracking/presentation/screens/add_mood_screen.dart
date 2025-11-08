import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/mood_data.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/mood_entry.dart';
import '../providers/mood_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/mood_selector_widget.dart';
import '../widgets/activity_selector_widget.dart';

class AddMoodScreen extends ConsumerStatefulWidget {
  final MoodEntry? existingEntry;

  const AddMoodScreen({super.key, this.existingEntry});

  @override
  ConsumerState<AddMoodScreen> createState() => _AddMoodScreenState();
}

class _AddMoodScreenState extends ConsumerState<AddMoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  MoodLevel? _selectedMood;
  List<String> _selectedActivities = [];
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      _selectedMood = MoodLevel.fromValue(widget.existingEntry!.moodLevel);
      _noteController.text = widget.existingEntry!.note ?? '';
      _selectedActivities = List.from(widget.existingEntry!.activities);
      _selectedDate = widget.existingEntry!.date;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingEntry == null ? 'Log Mood' : 'Edit Mood'),
        actions: [
          if (widget.existingEntry != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _showDeleteConfirmation,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Selection
              _buildDateSection(theme),
              const SizedBox(height: AppConstants.spacing24),

              // Mood Selection
              Text(
                'How are you feeling?',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppConstants.spacing16),
              MoodSelectorWidget(
                selectedMood: _selectedMood,
                onMoodSelected: (mood) {
                  setState(() {
                    _selectedMood = mood;
                  });
                  HapticFeedback.selectionClick();
                },
              ),
              if (_selectedMood != null) ...[
                const SizedBox(height: AppConstants.spacing16),
                Center(
                  child: Text(
                    MoodQuotes.getRandomQuote(_selectedMood!),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spacing32),

              // Note Section
              Text(
                'Add a note (optional)',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppConstants.spacing12),
              TextFormField(
                controller: _noteController,
                maxLines: 5,
                maxLength: AppConstants.maxNoteLength,
                decoration: const InputDecoration(
                  hintText: 'What made you feel this way?',
                  counterText: '',
                ),
                validator: Validators.validateNote,
              ),
              const SizedBox(height: AppConstants.spacing8),
              Text(
                '${_noteController.text.length}/${AppConstants.maxNoteLength}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppConstants.spacing24),

              // Activities Section
              Text(
                'Activities',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppConstants.spacing12),
              ActivitySelectorWidget(
                availableActivities: settings.settings.defaultActivities,
                selectedActivities: _selectedActivities,
                onActivitiesChanged: (activities) {
                  setState(() {
                    _selectedActivities = activities;
                  });
                },
              ),
              const SizedBox(height: AppConstants.spacing32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveMoodEntry,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.existingEntry == null ? 'Save Mood' : 'Update Mood',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSection(ThemeData theme) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: const Text('Date'),
        subtitle: Text(
          _selectedDate.toString().split(' ')[0],
          style: theme.textTheme.bodyMedium,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _selectDate,
      ),
    );
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _saveMoodEntry() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedMood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a mood'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final entry = MoodEntry(
        id: widget.existingEntry?.id ?? const Uuid().v4(),
        date: _selectedDate,
        moodLevel: _selectedMood!.value,
        moodLabel: _selectedMood!.label,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        activities: _selectedActivities,
        photoPath: widget.existingEntry?.photoPath,
        createdAt: widget.existingEntry?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.existingEntry == null) {
        await ref.read(moodEntriesProvider.notifier).addEntry(entry);
      } else {
        await ref.read(moodEntriesProvider.notifier).updateEntry(entry);
      }

      if (mounted) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingEntry == null
                  ? 'Mood logged successfully!'
                  : 'Mood updated successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save mood: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Mood Entry'),
        content: const Text('Are you sure you want to delete this mood entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.existingEntry != null) {
      await ref
          .read(moodEntriesProvider.notifier)
          .deleteEntry(widget.existingEntry!.id);

      if (mounted) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mood entry deleted'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pop(context);
      }
    }
  }
}
