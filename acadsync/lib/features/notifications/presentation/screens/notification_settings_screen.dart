import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/notification_providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(notificationSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          // General Settings
          Text(
            'General',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Receive notifications on this device'),
                  value: settings.pushNotificationsEnabled,
                  onChanged: (value) {
                    ref
                        .read(notificationSettingsProvider.notifier)
                        .togglePushNotifications(value);
                  },
                  secondary: const Icon(Icons.notifications_active),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Receive notifications via email'),
                  value: settings.emailNotificationsEnabled,
                  onChanged: (value) {
                    ref
                        .read(notificationSettingsProvider.notifier)
                        .toggleEmailNotifications(value);
                  },
                  secondary: const Icon(Icons.email),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Notification Types
          Text(
            'Notification Types',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _buildNotificationTypeToggle(
                  context,
                  ref,
                  NotificationType.substitution,
                  'Substitutions',
                  'Substitution requests and updates',
                  Icons.swap_horiz,
                  settings,
                ),
                const Divider(height: 1),
                _buildNotificationTypeToggle(
                  context,
                  ref,
                  NotificationType.request,
                  'Requests',
                  'Leave and on-duty request updates',
                  Icons.assignment,
                  settings,
                ),
                const Divider(height: 1),
                _buildNotificationTypeToggle(
                  context,
                  ref,
                  NotificationType.schedule,
                  'Schedule Changes',
                  'Timetable and schedule updates',
                  Icons.calendar_today,
                  settings,
                ),
                const Divider(height: 1),
                _buildNotificationTypeToggle(
                  context,
                  ref,
                  NotificationType.announcement,
                  'Announcements',
                  'Important announcements and notices',
                  Icons.campaign,
                  settings,
                ),
                const Divider(height: 1),
                _buildNotificationTypeToggle(
                  context,
                  ref,
                  NotificationType.file,
                  'Files',
                  'New files and documents',
                  Icons.insert_drive_file,
                  settings,
                ),
                const Divider(height: 1),
                _buildNotificationTypeToggle(
                  context,
                  ref,
                  NotificationType.system,
                  'System',
                  'System updates and maintenance',
                  Icons.info,
                  settings,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quiet Hours
          Text(
            'Quiet Hours',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Enable Quiet Hours'),
                  subtitle: const Text('Mute notifications during specified hours'),
                  value: settings.quietHoursEnabled,
                  onChanged: (value) {
                    ref
                        .read(notificationSettingsProvider.notifier)
                        .setQuietHours(value);
                  },
                  secondary: const Icon(Icons.bedtime),
                ),
                if (settings.quietHoursEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Start Time'),
                    trailing: Text(
                      settings.quietHoursStart?.format() ?? '10:00 PM',
                      style: theme.textTheme.titleMedium,
                    ),
                    onTap: () {
                      // TODO: Show time picker
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Time picker coming soon')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('End Time'),
                    trailing: Text(
                      settings.quietHoursEnd?.format() ?? '07:00 AM',
                      style: theme.textTheme.titleMedium,
                    ),
                    onTap: () {
                      // TODO: Show time picker
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Time picker coming soon')),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Additional Options
          Text(
            'Additional Options',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.vibration),
                  title: const Text('Vibration'),
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {
                      // TODO: Implement vibration toggle
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.volume_up),
                  title: const Text('Sound'),
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {
                      // TODO: Implement sound toggle
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.music_note),
                  title: const Text('Notification Sound'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // TODO: Show sound picker
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sound picker coming soon')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Test Notification Button
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test notification sent!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.send),
            label: const Text('Send Test Notification'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTypeToggle(
    BuildContext context,
    WidgetRef ref,
    NotificationType type,
    String title,
    String subtitle,
    IconData icon,
    NotificationSettings settings,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: settings.enabledTypes[type] ?? true,
      onChanged: (value) {
        ref
            .read(notificationSettingsProvider.notifier)
            .toggleNotificationType(type, value);
      },
      secondary: Icon(icon),
    );
  }
}
