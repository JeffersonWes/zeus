import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/academic_api_service.dart';
import '../../data/datasources/public_api_service.dart';
import '../../data/repositories/academic_repository.dart';
import '../../data/repositories/public_repository.dart';

// Academic API Service Provider
final academicApiServiceProvider = Provider<AcademicApiService>((ref) {
  return AcademicApiService(DioClient.instance);
});

// Public API Service Provider (No Auth Required)
final publicApiServiceProvider = Provider<PublicApiService>((ref) {
  return PublicApiService(DioClient.instance);
});

// Academic Repository Provider
final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  final apiService = ref.watch(academicApiServiceProvider);
  return AcademicRepository(apiService);
});

// Public Repository Provider (No Auth Required)
final publicRepositoryProvider = Provider<PublicRepository>((ref) {
  final apiService = ref.watch(publicApiServiceProvider);
  return PublicRepository(apiService);
});

// Departments Provider (Public - No Auth Required)
final departmentsProvider = FutureProvider<List<Department>>((ref) async {
  final repository = ref.watch(publicRepositoryProvider);
  return await repository.getDepartments();
});

// Sections Provider - depends on selected department (Public - No Auth Required)
final sectionsProvider = FutureProvider.family<List<Section>, String?>((ref, departmentId) async {
  if (departmentId == null) return [];
  
  final repository = ref.watch(publicRepositoryProvider);
  return await repository.getSections(departmentId: departmentId);
});

// Sections by Department and Year Provider (Public - No Auth Required)
final sectionsByDepartmentAndYearProvider = FutureProvider.family<List<Section>, ({String? departmentId, int? year})>((ref, params) async {
  if (params.departmentId == null) return [];
  
  final repository = ref.watch(publicRepositoryProvider);
  return await repository.getSections(
    departmentId: params.departmentId,
    year: params.year,
  );
});

// Department by ID Provider
final departmentByIdProvider = FutureProvider.family<Department, String>((ref, departmentId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return await repository.getDepartmentById(departmentId);
});

// Section by ID Provider
final sectionByIdProvider = FutureProvider.family<Section, String>((ref, sectionId) async {
  final repository = ref.watch(academicRepositoryProvider);
  return await repository.getSectionById(sectionId);
});
