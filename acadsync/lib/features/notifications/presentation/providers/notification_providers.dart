import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/notification_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/notification_api_service.dart';

final notificationApiServiceProvider = Provider<NotificationApiService>((ref) {
  return NotificationApiService(DioClient.instance);
});

/// All notifications provider
final notificationsProvider = FutureProvider<List<NotificationModel>>((ref) async {
  final apiService = ref.watch(notificationApiServiceProvider);

  try {
    return await apiService.getNotifications(limit: 100);
  } on DioException catch (error) {
    throw Exception(_mapDioError(error));
  }
});

/// Unread notifications provider
final unreadNotificationsProvider = FutureProvider<List<NotificationModel>>((ref) async {
  final allNotifications = await ref.watch(notificationsProvider.future);
  return allNotifications.where((notification) => !notification.isRead).toList();
});

/// Unread count provider
final unreadCountProvider = FutureProvider<int>((ref) async {
  final notifications = await ref.watch(notificationsProvider.future);
  return notifications.where((notification) => !notification.isRead).length;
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

/// Notification type enum
enum NotificationType {
  substitution,
  request,
  schedule,
  announcement,
  file,
  system,
}

 
String _mapDioError(DioException error) {
  final response = error.response;
  if (response != null) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data['message'] as String? ?? 'Failed to load notifications.';
    }
  }

  return error.message ?? 'Failed to load notifications.';
}
