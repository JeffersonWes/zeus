import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/notification_model.dart';

part 'notification_api_service.g.dart';

@RestApi()
abstract class NotificationApiService {
  factory NotificationApiService(Dio dio, {String baseUrl}) = _NotificationApiService;

  // Notification Management
  @GET(ApiConstants.notifications)
  Future<List<NotificationModel>> getNotifications({
    @Query('type') String? type,
    @Query('priority') String? priority,
    @Query('is_read') bool? isRead,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('${ApiConstants.notifications}/unread')
  Future<List<NotificationModel>> getUnreadNotifications();

  @GET('${ApiConstants.notifications}/count')
  Future<Map<String, int>> getNotificationCounts();

  @GET('${ApiConstants.notifications}/{id}')
  Future<NotificationModel> getNotificationById(@Path('id') String notificationId);

  @POST(ApiConstants.notifications)
  Future<NotificationModel> createNotification(@Body() Map<String, dynamic> notificationData);

  @PUT('${ApiConstants.notifications}/{id}/read')
  Future<NotificationModel> markAsRead(@Path('id') String notificationId);

  @PUT('${ApiConstants.notifications}/{id}/unread')
  Future<NotificationModel> markAsUnread(@Path('id') String notificationId);

  @PUT('${ApiConstants.notifications}/mark-all-read')
  Future<Map<String, dynamic>> markAllAsRead();

  @PUT('${ApiConstants.notifications}/{id}/archive')
  Future<NotificationModel> archiveNotification(@Path('id') String notificationId);

  @DELETE('${ApiConstants.notifications}/{id}')
  Future<void> deleteNotification(@Path('id') String notificationId);

  // Bulk Operations
  @POST('${ApiConstants.notifications}/bulk-read')
  Future<Map<String, dynamic>> bulkMarkAsRead(@Body() List<String> notificationIds);

  @POST('${ApiConstants.notifications}/bulk-delete')
  Future<Map<String, dynamic>> bulkDeleteNotifications(@Body() List<String> notificationIds);

  // Notification Settings
  @GET('${ApiConstants.notifications}/settings')
  Future<Map<String, dynamic>> getNotificationSettings();

  @PUT('${ApiConstants.notifications}/settings')
  Future<Map<String, dynamic>> updateNotificationSettings(
    @Body() Map<String, dynamic> settings,
  );

  // Push Notification Registration
  @POST('${ApiConstants.notifications}/register-device')
  Future<Map<String, dynamic>> registerDevice(@Body() Map<String, dynamic> deviceData);

  @DELETE('${ApiConstants.notifications}/unregister-device')
  Future<void> unregisterDevice(@Body() Map<String, dynamic> deviceData);
}
