import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/models/api_response_models.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../../core/services/cache_service.dart';
import '../datasources/academic_api_service.dart';

class AcademicRepositoryCached {
  final AcademicApiService _apiService;

  AcademicRepositoryCached(this._apiService);

  // Department Management with Caching
  Future<List<Department>> getDepartments({bool forceRefresh = false}) async {
    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh && CacheService.isCachingEnabled()) {
        if (CacheService.isDepartmentsCacheValid()) {
          final cachedDepartments = CacheService.getCachedDepartments();
          if (cachedDepartments.isNotEmpty) {
            debugPrint('Returning cached departments: ${cachedDepartments.length}');
            return cachedDepartments;
          }
        }
      }

      // Fetch from API
      debugPrint('Fetching departments from API');
      final response = await _apiService.getDepartments();
      final departments = _parseDepartments(response);
      
      // Cache the results
      if (CacheService.isCachingEnabled()) {
        await CacheService.cacheDepartments(departments);
        await CacheService.setLastSyncTime('departments');
      }
      
      return departments;
    } on DioException catch (e) {
      // If API fails, try to return cached data
      if (CacheService.isCachingEnabled()) {
        final cachedDepartments = CacheService.getCachedDepartments();
        if (cachedDepartments.isNotEmpty) {
          debugPrint('API failed, returning cached departments: ${cachedDepartments.length}');
          return cachedDepartments;
        }
      }
      throw _handleDioError(e);
    }
  }

  Future<Department> getDepartmentById(String departmentId) async {
    try {
      // Try to find in cache first
      if (CacheService.isCachingEnabled()) {
        final cachedDepartments = CacheService.getCachedDepartments();
        final cachedDept = cachedDepartments.where((d) => d.id == departmentId).isNotEmpty 
            ? cachedDepartments.where((d) => d.id == departmentId).first 
            : null;
        if (cachedDept != null && CacheService.isDepartmentsCacheValid()) {
          debugPrint('Returning cached department: ${cachedDept.name}');
          return cachedDept;
        }
      }

      // Fetch from API
      debugPrint('Fetching department from API: $departmentId');
      return await _apiService.getDepartmentById(departmentId);
    } on DioException catch (e) {
      // If API fails, try cached data
      if (CacheService.isCachingEnabled()) {
        final cachedDepartments = CacheService.getCachedDepartments();
        final cachedDept = cachedDepartments.where((d) => d.id == departmentId).isNotEmpty 
            ? cachedDepartments.where((d) => d.id == departmentId).first 
            : null;
        if (cachedDept != null) {
          debugPrint('API failed, returning cached department: ${cachedDept.name}');
          return cachedDept;
        }
      }
      throw _handleDioError(e);
    }
  }

  Future<Department> createDepartment(Map<String, dynamic> departmentData) async {
    try {
      final department = await _apiService.createDepartment(departmentData);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('departments');
      }
      
      return department;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Department> updateDepartment(String departmentId, Map<String, dynamic> departmentData) async {
    try {
      final department = await _apiService.updateDepartment(departmentId, departmentData);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('departments');
      }
      
      return department;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteDepartment(String departmentId) async {
    try {
      await _apiService.deleteDepartment(departmentId);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('departments');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Section Management with Caching
  Future<List<Section>> getSections({
    String? departmentId,
    String? year,
    String? semester,
    bool forceRefresh = false,
  }) async {
    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh && CacheService.isCachingEnabled()) {
        if (CacheService.isSectionsCacheValid()) {
          final cachedSections = CacheService.getCachedSections();
          if (cachedSections.isNotEmpty) {
            // Filter cached sections based on parameters
            var filteredSections = cachedSections;
            if (departmentId != null) {
              filteredSections = filteredSections.where((s) => s.departmentId == departmentId).toList();
            }
            if (year != null) {
              filteredSections = filteredSections.where((s) => s.year == year).toList();
            }
            if (semester != null) {
              filteredSections = filteredSections.where((s) => s.semester == semester).toList();
            }
            
            debugPrint('Returning cached sections: ${filteredSections.length}');
            return filteredSections;
          }
        }
      }

      // Fetch from API
      debugPrint('Fetching sections from API');
      final response = await _apiService.getSections(
        departmentId: departmentId,
        year: year,
        semester: semester,
      );
      final sections = _parseSections(response);
      
      // Cache the results (cache all sections, not just filtered ones)
      if (CacheService.isCachingEnabled()) {
        // Get all sections to cache
        final allSectionsResponse = await _apiService.getSections();
        final allSections = _parseSections(allSectionsResponse);
        await CacheService.cacheSections(allSections);
        await CacheService.setLastSyncTime('sections');
      }
      
      return sections;
    } on DioException catch (e) {
      // If API fails, try to return cached data
      if (CacheService.isCachingEnabled()) {
        final cachedSections = CacheService.getCachedSections();
        if (cachedSections.isNotEmpty) {
          var filteredSections = cachedSections;
          if (departmentId != null) {
            filteredSections = filteredSections.where((s) => s.departmentId == departmentId).toList();
          }
          if (year != null) {
            filteredSections = filteredSections.where((s) => s.year == year).toList();
          }
          if (semester != null) {
            filteredSections = filteredSections.where((s) => s.semester == semester).toList();
          }
          
          debugPrint('API failed, returning cached sections: ${filteredSections.length}');
          return filteredSections;
        }
      }
      throw _handleDioError(e);
    }
  }

  Future<Section> getSectionById(String sectionId) async {
    try {
      // Try to find in cache first
      if (CacheService.isCachingEnabled()) {
        final cachedSections = CacheService.getCachedSections();
        final cachedSection = cachedSections.where((s) => s.id == sectionId).isNotEmpty 
            ? cachedSections.where((s) => s.id == sectionId).first 
            : null;
        if (cachedSection != null && CacheService.isSectionsCacheValid()) {
          debugPrint('Returning cached section: ${cachedSection.name}');
          return cachedSection;
        }
      }

      // Fetch from API
      debugPrint('Fetching section from API: $sectionId');
      return await _apiService.getSectionById(sectionId);
    } on DioException catch (e) {
      // If API fails, try cached data
      if (CacheService.isCachingEnabled()) {
        final cachedSections = CacheService.getCachedSections();
        final cachedSection = cachedSections.where((s) => s.id == sectionId).isNotEmpty 
            ? cachedSections.where((s) => s.id == sectionId).first 
            : null;
        if (cachedSection != null) {
          debugPrint('API failed, returning cached section: ${cachedSection.name}');
          return cachedSection;
        }
      }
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
      final section = _parseSection(response);

      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('sections');
      }

      return section;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Section> updateSection(String sectionId, Map<String, dynamic> sectionData) async {
    try {
      final section = await _apiService.updateSection(sectionId, sectionData);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('sections');
      }
      
      return section;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSection(String sectionId) async {
    try {
      await _apiService.deleteSection(sectionId);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('sections');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Subject Management with Caching
  Future<List<Subject>> getSubjects({
    String? departmentId,
    String? year,
    String? semester,
    String? type,
    bool forceRefresh = false,
  }) async {
    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh && CacheService.isCachingEnabled()) {
        if (CacheService.isSubjectsCacheValid()) {
          final cachedSubjects = CacheService.getCachedSubjects();
          if (cachedSubjects.isNotEmpty) {
            // Filter cached subjects based on parameters
            var filteredSubjects = cachedSubjects;
            if (departmentId != null) {
              filteredSubjects = filteredSubjects.where((s) => s.departmentId == departmentId).toList();
            }
            if (year != null) {
              filteredSubjects = filteredSubjects.where((s) => s.year == year).toList();
            }
            if (semester != null) {
              filteredSubjects = filteredSubjects.where((s) => s.semester == semester).toList();
            }
            if (type != null) {
              filteredSubjects = filteredSubjects.where((s) => s.type == type).toList();
            }
            
            debugPrint('Returning cached subjects: ${filteredSubjects.length}');
            return filteredSubjects;
          }
        }
      }

      // Fetch from API
      debugPrint('Fetching subjects from API');
      final response = await _apiService.getSubjects(
        departmentId: departmentId,
        year: year,
        semester: semester,
        type: type,
      );
      final subjects = _parseSubjects(response);
      
      // Cache the results
      if (CacheService.isCachingEnabled()) {
        // Get all subjects to cache
        final allSubjectsResponse = await _apiService.getSubjects();
        final allSubjects = _parseSubjects(allSubjectsResponse);
        await CacheService.cacheSubjects(allSubjects);
        await CacheService.setLastSyncTime('subjects');
      }
      
      return subjects;
    } on DioException catch (e) {
      // If API fails, try to return cached data
      if (CacheService.isCachingEnabled()) {
        final cachedSubjects = CacheService.getCachedSubjects();
        if (cachedSubjects.isNotEmpty) {
          var filteredSubjects = cachedSubjects;
          if (departmentId != null) {
            filteredSubjects = filteredSubjects.where((s) => s.departmentId == departmentId).toList();
          }
          if (year != null) {
            filteredSubjects = filteredSubjects.where((s) => s.year == year).toList();
          }
          if (semester != null) {
            filteredSubjects = filteredSubjects.where((s) => s.semester == semester).toList();
          }
          if (type != null) {
            filteredSubjects = filteredSubjects.where((s) => s.type == type).toList();
          }
          
          debugPrint('API failed, returning cached subjects: ${filteredSubjects.length}');
          return filteredSubjects;
        }
      }
      throw _handleDioError(e);
    }
  }

  Future<Subject> getSubjectById(String subjectId) async {
    try {
      // Try to find in cache first
      if (CacheService.isCachingEnabled()) {
        final cachedSubjects = CacheService.getCachedSubjects();
        final cachedSubject = cachedSubjects.where((s) => s.id == subjectId).isNotEmpty 
            ? cachedSubjects.where((s) => s.id == subjectId).first 
            : null;
        if (cachedSubject != null && CacheService.isSubjectsCacheValid()) {
          debugPrint('Returning cached subject: ${cachedSubject.name}');
          return cachedSubject;
        }
      }

      // Fetch from API
      debugPrint('Fetching subject from API: $subjectId');
      return await _apiService.getSubjectById(subjectId);
    } on DioException catch (e) {
      // If API fails, try cached data
      if (CacheService.isCachingEnabled()) {
        final cachedSubjects = CacheService.getCachedSubjects();
        final cachedSubject = cachedSubjects.where((s) => s.id == subjectId).isNotEmpty 
            ? cachedSubjects.where((s) => s.id == subjectId).first 
            : null;
        if (cachedSubject != null) {
          debugPrint('API failed, returning cached subject: ${cachedSubject.name}');
          return cachedSubject;
        }
      }
      throw _handleDioError(e);
    }
  }

  Future<Subject> createSubject(Map<String, dynamic> subjectData) async {
    try {
      final subject = await _apiService.createSubject(subjectData);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('subjects');
      }
      
      return subject;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Subject> updateSubject(String subjectId, Map<String, dynamic> subjectData) async {
    try {
      final subject = await _apiService.updateSubject(subjectId, subjectData);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('subjects');
      }
      
      return subject;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteSubject(String subjectId) async {
    try {
      await _apiService.deleteSubject(subjectId);
      
      // Invalidate cache to force refresh
      if (CacheService.isCachingEnabled()) {
        await CacheService.invalidateCache('subjects');
      }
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

  // Cache management methods
  Future<void> refreshCache() async {
    if (CacheService.isCachingEnabled()) {
      await getDepartments(forceRefresh: true);
      await getSections(forceRefresh: true);
      await getSubjects(forceRefresh: true);
    }
  }

  Future<void> clearCache() async {
    if (CacheService.isCachingEnabled()) {
      await CacheService.invalidateCache('departments');
      await CacheService.invalidateCache('sections');
      await CacheService.invalidateCache('subjects');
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
