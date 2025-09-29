import 'package:dio/dio.dart';
import '../../../../core/models/substitution_model.dart';
import '../../../../core/models/request_model.dart';
import '../datasources/workflow_api_service.dart';

class WorkflowRepository {
  final WorkflowApiService _apiService;

  WorkflowRepository(this._apiService);

  // Substitution Management
  Future<List<Substitution>> getSubstitutions({
    String? teacherId,
    String? sectionId,
    String? date,
    String? status,
    int? page,
    int? limit,
  }) async {
    try {
      return await _apiService.getSubstitutions(
        teacherId: teacherId,
        sectionId: sectionId,
        date: date,
        status: status,
        page: page,
        limit: limit,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Substitution>> getTodaySubstitutions({
    String? teacherId,
    String? sectionId,
  }) async {
    try {
      return await _apiService.getTodaySubstitutions(
        teacherId: teacherId,
        sectionId: sectionId,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Substitution>> getMySubstitutions({
    String? type,
    String? status,
  }) async {
    try {
      return await _apiService.getMySubstitutions(
        type: type,
        status: status,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Substitution> getSubstitutionById(String substitutionId) async {
    try {
      return await _apiService.getSubstitutionById(substitutionId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Substitution> createSubstitution(Map<String, dynamic> substitutionData) async {
    try {
      return await _apiService.createSubstitution(substitutionData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Substitution> updateSubstitution(String substitutionId, Map<String, dynamic> substitutionData) async {
    try {
      return await _apiService.updateSubstitution(substitutionId, substitutionData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Substitution> approveSubstitution(String substitutionId, Map<String, dynamic> approvalData) async {
    try {
      return await _apiService.approveSubstitution(substitutionId, approvalData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Substitution> rejectSubstitution(String substitutionId, Map<String, dynamic> rejectionData) async {
    try {
      return await _apiService.rejectSubstitution(substitutionId, rejectionData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSubstitution(String substitutionId) async {
    try {
      await _apiService.deleteSubstitution(substitutionId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Request Management
  Future<List<Request>> getAllRequests({
    String? type,
    String? studentId,
    String? sectionId,
    String? status,
    int? page,
    int? limit,
  }) async {
    try {
      return await _apiService.getAllRequests(
        type: type,
        studentId: studentId,
        sectionId: sectionId,
        status: status,
        page: page,
        limit: limit,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Request>> getMyRequests({
    String? type,
    String? status,
  }) async {
    try {
      return await _apiService.getMyRequests(
        type: type,
        status: status,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Request>> getPendingApprovalRequests({
    String? type,
  }) async {
    try {
      return await _apiService.getPendingApprovalRequests(type: type);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Request> getRequestById(String requestId) async {
    try {
      return await _apiService.getRequestById(requestId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Request> createOnDutyRequest(Map<String, dynamic> requestData) async {
    try {
      return await _apiService.createOnDutyRequest(requestData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Request> createLeaveRequest(Map<String, dynamic> requestData) async {
    try {
      return await _apiService.createLeaveRequest(requestData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Request> updateRequest(String requestId, Map<String, dynamic> requestData) async {
    try {
      return await _apiService.updateRequest(requestId, requestData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Request> approveRequest(String requestId, Map<String, dynamic> approvalData) async {
    try {
      return await _apiService.approveRequest(requestId, approvalData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Request> rejectRequest(String requestId, Map<String, dynamic> rejectionData) async {
    try {
      return await _apiService.rejectRequest(requestId, rejectionData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteRequest(String requestId) async {
    try {
      await _apiService.deleteRequest(requestId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Statistics
  Future<Map<String, dynamic>> getRequestStats({
    String? type,
    String? period,
  }) async {
    try {
      final response = await _apiService.getRequestStats(
        type: type,
        period: period,
      );
      return response.stats;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getSubstitutionStats({
    String? period,
  }) async {
    try {
      final response = await _apiService.getSubstitutionStats(
        period: period,
      );
      return response.stats;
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
            return 'Request not found.';
          case 409:
            return data?['message'] ?? 'Conflict. Request already exists or limit exceeded.';
          case 422:
            return data?['message'] ?? 'Validation error. Please check request details.';
          case 429:
            return 'Too many requests. Please try again later.';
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
