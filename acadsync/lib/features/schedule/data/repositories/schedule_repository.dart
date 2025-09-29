import 'package:dio/dio.dart';
import '../../../../core/models/schedule_model.dart';
import '../datasources/schedule_api_service.dart';

class ScheduleRepository {
  final ScheduleApiService _apiService;
  ScheduleRepository(this._apiService);

  // Schedule Management
  Future<List<Schedule>> getSchedules({
    String? sectionId,
    String? teacherId,
    String? dayOrder,
    String? dayOfWeek,
    String? date,
  }) async {
    try {
      return await _apiService.getSchedules(
        sectionId: sectionId,
        teacherId: teacherId,
        dayOrder: dayOrder,
        dayOfWeek: dayOfWeek,
        date: date,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Schedule>> getTodaySchedule({
    String? sectionId,
    String? teacherId,
  }) async {
    try {
      return await _apiService.getTodaySchedule(
        sectionId: sectionId,
        teacherId: teacherId,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, List<Schedule>>> getWeekSchedule({
    String? sectionId,
    String? teacherId,
    String? startDate,
  }) async {
    try {
      return await _apiService.getWeekSchedule(
        sectionId: sectionId,
        teacherId: teacherId,
        startDate: startDate,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Schedule> getScheduleById(String scheduleId) async {
    try {
      return await _apiService.getScheduleById(scheduleId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Schedule> createSchedule(Map<String, dynamic> scheduleData) async {
    try {
      return await _apiService.createSchedule(scheduleData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Schedule> updateSchedule(String scheduleId, Map<String, dynamic> scheduleData) async {
    try {
      return await _apiService.updateSchedule(scheduleId, scheduleData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSchedule(String scheduleId) async {
    try {
      await _apiService.deleteSchedule(scheduleId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Timetable Management
  Future<Map<String, dynamic>> getTimetable({
    String? sectionId,
    String? teacherId,
  }) async {
    try {
      final response = await _apiService.getTimetable(
        sectionId: sectionId,
        teacherId: teacherId,
      );
      return response.toJson();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> generateTimetable(Map<String, dynamic> timetableData) async {
    try {
      final response = await _apiService.generateTimetable(timetableData);
      return response.toJson();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Schedule>> bulkUpdateSchedules(List<Map<String, dynamic>> schedules) async {
    try {
      final requestData = {'schedules': schedules};
      return await _apiService.bulkUpdateSchedules(requestData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Day Order Management
  Future<Map<String, dynamic>> getCurrentDayOrder() async {
    try {
      final response = await _apiService.getCurrentDayOrder();
      return response.toJson();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> setDayOrder(Map<String, dynamic> dayOrderData) async {
    try {
      final response = await _apiService.setDayOrder(dayOrderData);
      return response.toJson();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Period Configuration
  Future<List<Map<String, dynamic>>> getPeriodConfiguration() async {
    try {
      final response = await _apiService.getPeriodConfiguration();
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> updatePeriodConfiguration(
    List<Map<String, dynamic>> periods,
  ) async {
    try {
      final periodsData = {'periods': periods};
      final response = await _apiService.updatePeriodConfiguration(periodsData);
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        switch (statusCode) {
          case 400:
            return data?['message'] ?? 'Invalid request. Please check your input.';
          case 401:
            return 'Unauthorized. Please login again.';
          case 403:
            return 'Access denied. You don\'t have permission to perform this action.';
          case 404:
            return 'Schedule not found.';
          case 409:
            return data?['message'] ?? 'Schedule conflict. Time slot already occupied.';
          case 422:
            return data?['message'] ?? 'Validation error. Please check schedule details.';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return data?['message'] ?? 'An error occurred. Please try again.';
        }
      
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      
      case DioExceptionType.unknown:
        if (error.error.toString().contains('SocketException')) {
          return 'No internet connection. Please check your network.';
        }
        return 'An unexpected error occurred. Please try again.';
      
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
