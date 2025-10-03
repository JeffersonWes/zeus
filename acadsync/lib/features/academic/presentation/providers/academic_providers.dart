import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../data/datasources/academic_api_service.dart';
import '../../data/repositories/academic_repository.dart';

// API Service Provider
final academicApiServiceProvider = Provider<AcademicApiService>((ref) {
  return AcademicApiService(DioClient.instance);
});

// Repository Provider
final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  final apiService = ref.watch(academicApiServiceProvider);
  return AcademicRepository(apiService);
});

// Department Providers
final departmentsProvider = FutureProvider<List<Department>>((ref) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getDepartments();
});

// Alias for admin screens
final allDepartmentsProvider = departmentsProvider;

final departmentByIdProvider = FutureProvider.family<Department, String>((ref, departmentId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getDepartmentById(departmentId);
});

// Department stats APIs don't exist in backend - removed to prevent errors
// TODO: Implement department stats endpoints in backend if needed

// Section Providers
final sectionsProvider = FutureProvider.family<List<Section>, SectionFilters>((ref, filters) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getSections(
    departmentId: filters.departmentId,
    year: filters.year,
    semester: filters.semester,
  );
});

final sectionByIdProvider = FutureProvider.family<Section, String>((ref, sectionId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getSectionById(sectionId);
});

final sectionStudentsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, sectionId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getSectionStudents(sectionId);
});

// Subject Providers
final subjectsProvider = FutureProvider.family<List<Subject>, SubjectFilters>((ref, filters) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getSubjects(
    departmentId: filters.departmentId,
    year: filters.year,
    semester: filters.semester,
    type: filters.type,
  );
});

final subjectByIdProvider = FutureProvider.family<Subject, String>((ref, subjectId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getSubjectById(subjectId);
});

final subjectNotifierProvider = StateNotifierProvider<SubjectNotifier, SubjectManagementState>((ref) {
  final repository = ref.watch(academicRepositoryProvider);
  return SubjectNotifier(repository, ref);
});

// Filter Classes
class SectionFilters {
  final String? departmentId;
  final String? year;
  final String? semester;

  const SectionFilters({
    this.departmentId,
    this.year,
    this.semester,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SectionFilters &&
          runtimeType == other.runtimeType &&
          departmentId == other.departmentId &&
          year == other.year &&
          semester == other.semester;

  @override
  int get hashCode => departmentId.hashCode ^ year.hashCode ^ semester.hashCode;
}

class SubjectNotifier extends StateNotifier<SubjectManagementState> {
  final AcademicRepository _repository;
  final Ref _ref;

  SubjectNotifier(this._repository, this._ref) : super(const SubjectManagementState());

  Future<void> createSubject({
    required String name,
    required String code,
    required String departmentId,
    required int year,
    required int semester,
    required int credits,
    SubjectFilters? filters,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final payload = <String, dynamic>{
        'name': name,
        'code': code,
        'department_id': departmentId,
        'year': year,
        'semester': semester,
        'credits': credits,
      };

      await _repository.createSubject(payload);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Subject created successfully',
      );

      if (filters != null) {
        _ref.invalidate(subjectsProvider(filters));
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateSubject({
    required String id,
    required String name,
    required String code,
    required String departmentId,
    required int year,
    required int semester,
    required int credits,
    SubjectFilters? filters,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final payload = <String, dynamic>{
        'name': name,
        'code': code,
        'department_id': departmentId,
        'year': year,
        'semester': semester,
        'credits': credits,
      };

      await _repository.updateSubject(id, payload);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Subject updated successfully',
      );

      if (filters != null) {
        _ref.invalidate(subjectsProvider(filters));
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteSubject({
    required String id,
    SubjectFilters? filters,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      await _repository.deleteSubject(id);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Subject deleted successfully',
      );

      if (filters != null) {
        _ref.invalidate(subjectsProvider(filters));
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      successMessage: null,
      error: null,
    );
  }
}

class SubjectManagementState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const SubjectManagementState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  SubjectManagementState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return SubjectManagementState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class SubjectFilters {
  final String? departmentId;
  final String? year;
  final String? semester;
  final String? type;

  const SubjectFilters({
    this.departmentId,
    this.year,
    this.semester,
    this.type,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectFilters &&
          runtimeType == other.runtimeType &&
          departmentId == other.departmentId &&
          year == other.year &&
          semester == other.semester &&
          type == other.type;

  @override
  int get hashCode => 
      departmentId.hashCode ^ year.hashCode ^ semester.hashCode ^ type.hashCode;
}

// Department Management State Notifier
final departmentNotifierProvider = StateNotifierProvider<DepartmentNotifier, DepartmentManagementState>((ref) {
  final repository = ref.watch(academicRepositoryProvider);
  return DepartmentNotifier(repository, ref);
});

class DepartmentNotifier extends StateNotifier<DepartmentManagementState> {
  final AcademicRepository _repository;
  final Ref _ref;

  DepartmentNotifier(this._repository, this._ref) : super(const DepartmentManagementState());

  Future<void> createDepartment({
    required String name,
    String? code,
    String? description,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final departmentData = <String, dynamic>{
        'name': name,
        if (code != null) 'code': code,
        if (description != null) 'description': description,
      };
      
      await _repository.createDepartment(departmentData);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Department created successfully',
      );
      
      // Refresh departments list
      _ref.invalidate(departmentsProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateDepartment({
    required String id,
    required String name,
    String? code,
    String? description,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final departmentData = <String, dynamic>{
        'name': name,
        if (code != null) 'code': code,
        if (description != null) 'description': description,
      };
      
      await _repository.updateDepartment(id, departmentData);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Department updated successfully',
      );
      
      // Refresh departments list
      _ref.invalidate(departmentsProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteDepartment(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _repository.deleteDepartment(id);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Department deleted successfully',
      );
      
      // Refresh departments list
      _ref.invalidate(departmentsProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      successMessage: null,
      error: null,
    );
  }
}

class DepartmentManagementState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const DepartmentManagementState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  DepartmentManagementState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return DepartmentManagementState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}
