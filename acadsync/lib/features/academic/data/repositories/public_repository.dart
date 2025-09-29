import 'package:dio/dio.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../datasources/public_api_service.dart';

class PublicRepository {
  final PublicApiService _apiService;

  PublicRepository(this._apiService);

  // Department Management (Public)
  Future<List<Department>> getDepartments() async {
    try {
      final response = await _apiService.getDepartments();
      return response.departments;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Section Management (Public)
  Future<List<Section>> getSections({
    String? departmentId,
    int? year,
  }) async {
    try {
      final response = await _apiService.getSections(
        departmentId: departmentId,
        year: year,
      );
      return response.sections ?? [];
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
            return 'Resource not found.';
          case 409:
            return data?['message'] ?? 'Conflict. Resource already exists.';
          case 422:
            return data?['message'] ?? 'Validation error. Please check your input.';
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
