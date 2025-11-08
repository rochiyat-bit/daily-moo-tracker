import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settingsState = ref.watch(settingsProvider);
    final settings = settingsState.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        children: [
          // Appearance Section
          Text(
            'Appearance',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacing12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  subtitle: Text(_getThemeModeLabel(settings.themeMode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showThemeDialog(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacing24),

          // Notifications Section
          Text(
            'Notifications',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacing12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Daily Reminders'),
                  subtitle: const Text('Get reminded to log your mood'),
                  value: settings.notificationEnabled,
                  onChanged: (value) {
                    ref
                        .read(settingsProvider.notifier)
                        .toggleNotification(value);
                  },
                ),
                if (settings.notificationEnabled)
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Reminder Time'),
                    subtitle: Text(
                      '${settings.notificationTime.hour.toString().padLeft(2, '0')}:${settings.notificationTime.minute.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _selectNotificationTime(context, ref),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacing24),

          // Activities Section
          Text(
            'Activities',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacing12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('Manage Activities'),
              subtitle: Text('${settings.defaultActivities.length} activities'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showActivitiesDialog(context, ref),
            ),
          ),
          const SizedBox(height: AppConstants.spacing24),

          // About Section
          Text(
            'About',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacing12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outlined),
                  title: const Text('App Version'),
                  subtitle: Text(AppConstants.appVersion),
                ),
                ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Show privacy policy
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacing24),

          // Reset Section
          Text(
            'Data Management',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacing12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore, color: Colors.orange),
              title: const Text(
                'Reset Settings',
                style: TextStyle(color: Colors.orange),
              ),
              subtitle: const Text('Restore default settings'),
              onTap: () => _showResetDialog(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      default:
        return 'System';
    }
  }

  Future<void> _showThemeDialog(BuildContext context, WidgetRef ref) async {
    final settingsState = ref.read(settingsProvider);
    final currentMode = settingsState.settings.themeMode;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: currentMode,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).updateThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: currentMode,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).updateThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('System'),
              value: ThemeMode.system,
              groupValue: currentMode,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).updateThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectNotificationTime(
      BuildContext context, WidgetRef ref) async {
    final settingsState = ref.read(settingsProvider);
    final currentTime = settingsState.settings.notificationTime;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: currentTime,
    );

    if (pickedTime != null) {
      ref.read(settingsProvider.notifier).updateNotificationTime(pickedTime);
    }
  }

  Future<void> _showActivitiesDialog(BuildContext context, WidgetRef ref) async {
    final settingsState = ref.read(settingsProvider);
    final activities = List<String>.from(settingsState.settings.defaultActivities);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Activities'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: activities.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(activities[index]),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    activities.removeAt(index);
                    ref
                        .read(settingsProvider.notifier)
                        .updateDefaultActivities(activities);
                    Navigator.pop(context);
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showResetDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'This will restore all settings to their default values. Your mood entries will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).resetToDefaults();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings reset to defaults'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}
