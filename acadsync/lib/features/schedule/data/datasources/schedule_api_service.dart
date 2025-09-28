import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/schedule_model.dart';

part 'schedule_api_service.g.dart';

@RestApi()
abstract class ScheduleApiService {
  factory ScheduleApiService(Dio dio, {String baseUrl}) = _ScheduleApiService;

  // Schedule Management
  @GET(ApiConstants.schedule)
  Future<List<Schedule>> getSchedules({
    @Query('section_id') String? sectionId,
    @Query('teacher_id') String? teacherId,
    @Query('day_order') String? dayOrder,
    @Query('day_of_week') String? dayOfWeek,
    @Query('date') String? date,
  });

  @GET('${ApiConstants.schedule}/today')
  Future<List<Schedule>> getTodaySchedule({
    @Query('section_id') String? sectionId,
    @Query('teacher_id') String? teacherId,
  });

  @GET('${ApiConstants.schedule}/week')
  Future<Map<String, List<Schedule>>> getWeekSchedule({
    @Query('section_id') String? sectionId,
    @Query('teacher_id') String? teacherId,
    @Query('start_date') String? startDate,
  });

  @GET('${ApiConstants.schedule}/{id}')
  Future<Schedule> getScheduleById(@Path('id') String scheduleId);

  @POST(ApiConstants.schedule)
  Future<Schedule> createSchedule(@Body() Map<String, dynamic> scheduleData);

  @PUT('${ApiConstants.schedule}/{id}')
  Future<Schedule> updateSchedule(
    @Path('id') String scheduleId,
    @Body() Map<String, dynamic> scheduleData,
  );

  @DELETE('${ApiConstants.schedule}/{id}')
  Future<void> deleteSchedule(@Path('id') String scheduleId);

  // Timetable Management
  @GET(ApiConstants.timetable)
  Future<Map<String, dynamic>> getTimetable({
    @Query('section_id') String? sectionId,
    @Query('teacher_id') String? teacherId,
  });

  @POST('${ApiConstants.timetable}/generate')
  Future<Map<String, dynamic>> generateTimetable(@Body() Map<String, dynamic> timetableData);

  @PUT('${ApiConstants.timetable}/bulk-update')
  Future<List<Schedule>> bulkUpdateSchedules(@Body() List<Map<String, dynamic>> schedules);

  // Day Order Management
  @GET('${ApiConstants.schedule}/day-order/current')
  Future<Map<String, dynamic>> getCurrentDayOrder();

  @POST('${ApiConstants.schedule}/day-order/set')
  Future<Map<String, dynamic>> setDayOrder(@Body() Map<String, dynamic> dayOrderData);

  // Period Configuration
  @GET('${ApiConstants.schedule}/periods')
  Future<List<Map<String, dynamic>>> getPeriodConfiguration();

  @PUT('${ApiConstants.schedule}/periods')
  Future<List<Map<String, dynamic>>> updatePeriodConfiguration(
    @Body() List<Map<String, dynamic>> periods,
  );
}
