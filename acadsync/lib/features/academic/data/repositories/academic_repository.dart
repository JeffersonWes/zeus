import 'package:acadsync/core/models/api_response_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../../../../core/models/subject_model.dart';
import '../datasources/academic_api_service.dart';

class AcademicRepository {
  final AcademicApiService _apiService;

  AcademicRepository(this._apiService);

  // Department Management
  Future<List<Department>> getDepartments() async {
    try {
      final response = await _apiService.getDepartments();
      return _parseDepartments(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Department> getDepartmentById(String departmentId) async {
    try {
      return await _apiService.getDepartmentById(departmentId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Department> createDepartment(Map<String, dynamic> departmentData) async {
    try {
      return await _apiService.createDepartment(departmentData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Department> updateDepartment(String departmentId, Map<String, dynamic> departmentData) async {
    try {
      return await _apiService.updateDepartment(departmentId, departmentData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteDepartment(String departmentId) async {
    try {
      await _apiService.deleteDepartment(departmentId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Section Management
  Future<List<Section>> getSections({
    String? departmentId,
    String? year,
    String? semester,
  }) async {
    try {
      final response = await _apiService.getSections(
        departmentId: departmentId,
        year: year,
        semester: semester,
      );
      return _parseSections(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Section> getSectionById(String sectionId) async {
    try {
      return await _apiService.getSectionById(sectionId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSectionStudents(String sectionId) async {
    try {
      final response = await _apiService.getSectionStudents(sectionId);
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Section> createSection(Map<String, dynamic> sectionData) async {
    try {
      final response = await _apiService.createSection(sectionData);
      debugPrint('AcademicRepository.createSection response: ${response.data}');
      return _parseSection(response);
    } on DioException catch (e) {
      debugPrint('AcademicRepository.createSection DioException: ${e.message} (status: ${e.response?.statusCode}) data: ${e.response?.data} error: ${e.error})');
      throw _handleDioError(e);
    }
  }

  Future<Section> updateSection(String sectionId, Map<String, dynamic> sectionData) async {
    try {
      return await _apiService.updateSection(sectionId, sectionData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSection(String sectionId) async {
    try {
      await _apiService.deleteSection(sectionId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Subject Management
  Future<List<Subject>> getSubjects({
    String? departmentId,
    String? year,
    String? semester,
    String? type,
  }) async {
    try {
      final response = await _apiService.getSubjects(
        departmentId: departmentId,
        year: year,
        semester: semester,
        type: type,
      );
      return _parseSubjects(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Subject> getSubjectById(String subjectId) async {
    try {
      return await _apiService.getSubjectById(subjectId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Subject> createSubject(Map<String, dynamic> subjectData) async {
    try {
      return await _apiService.createSubject(subjectData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Subject> updateSubject(String subjectId, Map<String, dynamic> subjectData) async {
    try {
      return await _apiService.updateSubject(subjectId, subjectData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSubject(String subjectId) async {
    try {
      await _apiService.deleteSubject(subjectId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Statistics
  Future<Map<String, dynamic>> getDepartmentStats(String departmentId) async {
    try {
      final response = await _apiService.getDepartmentStats(departmentId);
      return response.stats;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getAllDepartmentStats() async {
    try {
      final response = await _apiService.getAllDepartmentStats();
      return response.stats;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  List<Department> _parseDepartments(MapResponse response) {
    final items = _extractList(response.data, 'departments');
    return items
        .map((json) => Department.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<Section> _parseSections(MapResponse response) {
    final items = _extractList(response.data, 'sections');
    return items
        .map((json) => Section.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Section _parseSection(MapResponse response) {
    dynamic candidate = response.data['section'] ?? response.data['data'];

    candidate ??= response.data;

    if (candidate is List && candidate.isNotEmpty) {
      final item = candidate.firstWhere(
        (element) => element is Map,
        orElse: () => null,
      );
      if (item is Map) {
        return Section.fromJson(Map<String, dynamic>.from(item));
      }
    }

    if (candidate is Map) {
      return Section.fromJson(Map<String, dynamic>.from(candidate));
    }

    throw const FormatException('Invalid section response payload');
  }

  List<Subject> _parseSubjects(MapResponse response) {
    final items = _extractList(response.data, 'subjects');
    return items
        .map((json) => Subject.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<Map<String, dynamic>> _extractList(
    Map<String, dynamic> payload,
    String key,
  ) {
    final dynamic candidate = payload[key] ?? payload['data'] ?? payload['items'];

    if (candidate is List) {
      return candidate
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (candidate is Map) {
      return [Map<String, dynamic>.from(candidate)];
    }

    return const [];
  }

  String _handleDioError(DioException error) {
    debugPrint('AcademicRepository._handleDioError type=${error.type} status=${error.response?.statusCode} data=${error.response?.data} error=${error.error}');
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
