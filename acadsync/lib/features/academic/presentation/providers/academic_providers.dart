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

final departmentByIdProvider = FutureProvider.family<Department, String>((ref, departmentId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getDepartmentById(departmentId);
});

final departmentStatsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, departmentId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getDepartmentStats(departmentId);
});

final allDepartmentStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(academicRepositoryProvider);
  return repository.getAllDepartmentStats();
});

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
