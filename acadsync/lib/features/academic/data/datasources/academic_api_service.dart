import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../../core/models/api_response_models.dart';

part 'academic_api_service.g.dart';

@RestApi()
abstract class AcademicApiService {
  factory AcademicApiService(Dio dio, {String baseUrl}) = _AcademicApiService;

  // Department Management
  @GET(ApiConstants.departments)
  Future<MapResponse> getDepartments({
    @Query('limit') int? limit,
    @Query('offset') int? offset,
  });

  @GET('${ApiConstants.departments}/{id}')
  Future<Department> getDepartmentById(@Path('id') String departmentId);

  @POST(ApiConstants.departments)
  Future<Department> createDepartment(@Body() Map<String, dynamic> departmentData);

  @PUT('${ApiConstants.departments}/{id}')
  Future<Department> updateDepartment(
    @Path('id') String departmentId,
    @Body() Map<String, dynamic> departmentData,
  );

  @DELETE('${ApiConstants.departments}/{id}')
  Future<void> deleteDepartment(@Path('id') String departmentId);

  // Section Management
  @GET(ApiConstants.sections)
  Future<MapResponse> getSections({
    @Query('department_id') String? departmentId,
    @Query('year') String? year,
    @Query('semester') String? semester,
  });

  @GET('${ApiConstants.sections}/{id}')
  Future<Section> getSectionById(@Path('id') String sectionId);

  @GET('${ApiConstants.sections}/{id}/students')
  Future<ListMapResponse> getSectionStudents(@Path('id') String sectionId);

  @POST(ApiConstants.sections)
  Future<MapResponse> createSection(@Body() Map<String, dynamic> sectionData);

  @PUT('${ApiConstants.sections}/{id}')
  Future<Section> updateSection(
    @Path('id') String sectionId,
    @Body() Map<String, dynamic> sectionData,
  );

  @DELETE('${ApiConstants.sections}/{id}')
  Future<void> deleteSection(@Path('id') String sectionId);

  // Subject Management
  @GET(ApiConstants.subjects)
  Future<MapResponse> getSubjects({
    @Query('department_id') String? departmentId,
    @Query('year') String? year,
    @Query('semester') String? semester,
    @Query('type') String? type,
  });

  @GET('${ApiConstants.subjects}/{id}')
  Future<Subject> getSubjectById(@Path('id') String subjectId);

  @POST(ApiConstants.subjects)
  Future<Subject> createSubject(@Body() Map<String, dynamic> subjectData);

  @PUT('${ApiConstants.subjects}/{id}')
  Future<Subject> updateSubject(
    @Path('id') String subjectId,
    @Body() Map<String, dynamic> subjectData,
  );

  @DELETE('${ApiConstants.subjects}/{id}')
  Future<void> deleteSubject(@Path('id') String subjectId);

  // Department Statistics
  @GET('${ApiConstants.departments}/{id}/stats')
  Future<StatsResponse> getDepartmentStats(@Path('id') String departmentId);

  @GET('${ApiConstants.departments}/stats')
  Future<StatsResponse> getAllDepartmentStats();
}
