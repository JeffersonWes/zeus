import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/notification_model.dart';

// Placeholder providers for notifications
// TODO: Implement actual notification providers when notification repository is ready

/// All notifications provider
final notificationsProvider = FutureProvider<List<NotificationModel>>((ref) async {
  // TODO: Fetch from API
  return _getMockNotifications();
});

/// Unread notifications provider
final unreadNotificationsProvider = FutureProvider<List<NotificationModel>>((ref) async {
  final allNotifications = await ref.watch(notificationsProvider.future);
  return allNotifications.where((n) => !n.isRead).toList();
});

/// Unread count provider
final unreadCountProvider = FutureProvider<int>((ref) async {
  final unread = await ref.watch(unreadNotificationsProvider.future);
  return unread.length;
});

/// Notification settings provider
final notificationSettingsProvider = StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>((ref) {
  return NotificationSettingsNotifier();
});

/// Notification settings state notifier
class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  NotificationSettingsNotifier() : super(NotificationSettings.defaultSettings());

  void togglePushNotifications(bool value) {
    state = state.copyWith(pushNotificationsEnabled: value);
    // TODO: Save to backend/local storage
  }

  void toggleEmailNotifications(bool value) {
    state = state.copyWith(emailNotificationsEnabled: value);
    // TODO: Save to backend
  }

  void toggleNotificationType(NotificationType type, bool value) {
    final newTypes = Map<NotificationType, bool>.from(state.enabledTypes);
    newTypes[type] = value;
    state = state.copyWith(enabledTypes: newTypes);
    // TODO: Save to backend
  }

  void setQuietHours(bool enabled, {TimeOfDay? start, TimeOfDay? end}) {
    state = state.copyWith(
      quietHoursEnabled: enabled,
      quietHoursStart: start,
      quietHoursEnd: end,
    );
    // TODO: Save to backend
  }
}

/// Notification settings model
class NotificationSettings {
  final bool pushNotificationsEnabled;
  final bool emailNotificationsEnabled;
  final Map<NotificationType, bool> enabledTypes;
  final bool quietHoursEnabled;
  final TimeOfDay? quietHoursStart;
  final TimeOfDay? quietHoursEnd;

  NotificationSettings({
    required this.pushNotificationsEnabled,
    required this.emailNotificationsEnabled,
    required this.enabledTypes,
    required this.quietHoursEnabled,
    this.quietHoursStart,
    this.quietHoursEnd,
  });

  factory NotificationSettings.defaultSettings() {
    return NotificationSettings(
      pushNotificationsEnabled: true,
      emailNotificationsEnabled: true,
      enabledTypes: {
        NotificationType.substitution: true,
        NotificationType.request: true,
        NotificationType.schedule: true,
        NotificationType.announcement: true,
        NotificationType.file: true,
        NotificationType.system: true,
      },
      quietHoursEnabled: false,
    );
  }

  NotificationSettings copyWith({
    bool? pushNotificationsEnabled,
    bool? emailNotificationsEnabled,
    Map<NotificationType, bool>? enabledTypes,
    bool? quietHoursEnabled,
    TimeOfDay? quietHoursStart,
    TimeOfDay? quietHoursEnd,
  }) {
    return NotificationSettings(
      pushNotificationsEnabled: pushNotificationsEnabled ?? this.pushNotificationsEnabled,
      emailNotificationsEnabled: emailNotificationsEnabled ?? this.emailNotificationsEnabled,
      enabledTypes: enabledTypes ?? this.enabledTypes,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
    );
  }
}

/// TimeOfDay helper class
class TimeOfDay {
  final int hour;
  final int minute;

  TimeOfDay({required this.hour, required this.minute});

  String format() {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final period = hour < 12 ? 'AM' : 'PM';
    return '${h.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }
}

/// Notification type enum
enum NotificationType {
  substitution,
  request,
  schedule,
  announcement,
  file,
  system,
}

/// Mock notifications for testing
List<NotificationModel> _getMockNotifications() {
  final now = DateTime.now();
  return [
    NotificationModel(
      id: '1',
      title: 'Substitution Approved',
      message: 'Your substitution request for Period 3 has been approved',
      type: 'substitution',
      priority: 'high',
      recipientId: 'user-1',
      recipientType: 'user',
      isRead: false,
      createdAt: now.subtract(const Duration(hours: 1)),
    ),
    NotificationModel(
      id: '2',
      title: 'New Assignment',
      message: 'Mathematics assignment has been uploaded',
      type: 'file',
      priority: 'medium',
      recipientId: 'user-1',
      recipientType: 'user',
      isRead: false,
      createdAt: now.subtract(const Duration(hours: 3)),
    ),
    NotificationModel(
      id: '3',
      title: 'Schedule Updated',
      message: 'Your class schedule for tomorrow has been updated',
      type: 'schedule',
      priority: 'medium',
      recipientId: 'user-1',
      recipientType: 'user',
      isRead: true,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    NotificationModel(
      id: '4',
      title: 'Leave Request Approved',
      message: 'Your leave request has been approved by HOD',
      type: 'request',
      priority: 'high',
      recipientId: 'user-1',
      recipientType: 'user',
      isRead: true,
      createdAt: now.subtract(const Duration(days: 2)),
    ),
    NotificationModel(
      id: '5',
      title: 'System Maintenance',
      message: 'System will be under maintenance on Sunday 2 AM - 4 AM',
      type: 'system',
      priority: 'low',
      recipientId: 'user-1',
      recipientType: 'user',
      isRead: false,
      createdAt: now.subtract(const Duration(hours: 5)),
    ),
  ];
}
