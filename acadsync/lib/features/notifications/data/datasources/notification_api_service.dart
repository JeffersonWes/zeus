import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/notification_model.dart';
import '../../../../core/models/api_response_models.dart';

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
  Future<BulkOperationResponse> markAllAsRead();

  @PUT('${ApiConstants.notifications}/{id}/archive')
  Future<NotificationModel> archiveNotification(@Path('id') String notificationId);

  @DELETE('${ApiConstants.notifications}/{id}')
  Future<void> deleteNotification(@Path('id') String notificationId);

  // Bulk Operations
  @POST('${ApiConstants.notifications}/bulk-read')
  Future<BulkOperationResponse> bulkMarkAsRead(@Body() List<String> notificationIds);

  @POST('${ApiConstants.notifications}/bulk-delete')
  Future<BulkOperationResponse> bulkDeleteNotifications(@Body() List<String> notificationIds);

  // Notification Settings
  @GET('${ApiConstants.notifications}/settings')
  Future<NotificationSettingsResponse> getNotificationSettings();

  @PUT('${ApiConstants.notifications}/settings')
  Future<NotificationSettingsResponse> updateNotificationSettings(
    @Body() Map<String, dynamic> settings,
  );

  // Push Notification Registration
  @POST('${ApiConstants.notifications}/register-device')
  Future<MapResponse> registerDevice(@Body() Map<String, dynamic> deviceData);

  @DELETE('${ApiConstants.notifications}/unregister-device')
  Future<void> unregisterDevice(@Body() Map<String, dynamic> deviceData);
}
