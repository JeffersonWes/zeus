import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notification_providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final settingsNotifier = ref.read(notificationSettingsProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(context, 'Delivery Channels'),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Receive real-time alerts on this device'),
                  value: settings.pushNotificationsEnabled,
                  onChanged: settingsNotifier.togglePushNotifications,
                  secondary: const Icon(Icons.notifications_active_outlined),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Receive a summary in your inbox'),
                  value: settings.emailNotificationsEnabled,
                  onChanged: settingsNotifier.toggleEmailNotifications,
                  secondary: const Icon(Icons.email_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Notification Types'),
          Card(
            child: Column(
              children: [
                _NotificationTypeTile(
                  icon: Icons.swap_horiz,
                  title: 'Substitutions',
                  subtitle: 'Updates about substitution requests and approvals',
                  type: NotificationType.substitution,
                ),
                const Divider(height: 1),
                _NotificationTypeTile(
                  icon: Icons.assignment,
                  title: 'Requests',
                  subtitle: 'Leave and on-duty request status alerts',
                  type: NotificationType.request,
                ),
                const Divider(height: 1),
                _NotificationTypeTile(
                  icon: Icons.schedule,
                  title: 'Schedule',
                  subtitle: 'Class schedule changes and reminders',
                  type: NotificationType.schedule,
                ),
                const Divider(height: 1),
                _NotificationTypeTile(
                  icon: Icons.campaign_outlined,
                  title: 'Announcements',
                  subtitle: 'Campus-wide announcements and updates',
                  type: NotificationType.announcement,
                ),
                const Divider(height: 1),
                _NotificationTypeTile(
                  icon: Icons.insert_drive_file_outlined,
                  title: 'Files',
                  subtitle: 'New resources shared with you',
                  type: NotificationType.file,
                ),
                const Divider(height: 1),
                _NotificationTypeTile(
                  icon: Icons.info_outline,
                  title: 'System',
                  subtitle: 'Maintenance alerts and critical information',
                  type: NotificationType.system,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Quiet Hours'),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('Enable Quiet Hours'),
                  subtitle: const Text('Mute notifications during selected hours'),
                  value: settings.quietHoursEnabled,
                  onChanged: (value) => settingsNotifier.setQuietHours(value),
                  secondary: const Icon(Icons.nightlight_outlined),
                ),
                if (settings.quietHoursEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Start Time'),
                    subtitle: Text(settings.quietHoursStart?.format(context) ?? '10:00 PM'),
                    onTap: () => _showTimePicker(
                      context,
                      initialTime: settings.quietHoursStart ?? const TimeOfDay(hour: 22, minute: 0),
                      onSelected: (value) => settingsNotifier.setQuietHours(
                        true,
                        start: value,
                        end: settings.quietHoursEnd,
                      ),
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('End Time'),
                    subtitle: Text(settings.quietHoursEnd?.format(context) ?? '07:00 AM'),
                    onTap: () => _showTimePicker(
                      context,
                      initialTime: settings.quietHoursEnd ?? const TimeOfDay(hour: 7, minute: 0),
                      onSelected: (value) => settingsNotifier.setQuietHours(
                        true,
                        start: settings.quietHoursStart,
                        end: value,
                      ),
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Changes are saved automatically for this device. Device-specific push preferences are managed per login.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Future<void> _showTimePicker(
    BuildContext context, {
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    final result = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (result != null) {
      onSelected(result);
    }
  }
}

class _NotificationTypeTile extends ConsumerWidget {
  const _NotificationTypeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.type,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final NotificationType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);

    final enabled = settings.enabledTypes[type] ?? false;

    return SwitchListTile.adaptive(
      title: Text(title),
      subtitle: Text(subtitle),
      secondary: Icon(icon),
      value: enabled,
      onChanged: (value) => notifier.toggleNotificationType(type, value),
    );
  }
}
