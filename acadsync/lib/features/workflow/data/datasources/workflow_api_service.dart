import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/substitution_model.dart';
import '../../../../core/models/api_response_models.dart';

part 'workflow_api_service.g.dart';

@RestApi()
abstract class WorkflowApiService {
  factory WorkflowApiService(Dio dio, {String baseUrl}) = _WorkflowApiService;

  // Substitution Management
  @GET(ApiConstants.substitutions)
  Future<List<Substitution>> getSubstitutions({
    @Query('teacher_id') String? teacherId,
    @Query('section_id') String? sectionId,
    @Query('date') String? date,
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('${ApiConstants.substitutions}/today')
  Future<List<Substitution>> getTodaySubstitutions({
    @Query('teacher_id') String? teacherId,
    @Query('section_id') String? sectionId,
  });

  @GET('${ApiConstants.substitutions}/my')
  Future<List<Substitution>> getMySubstitutions({
    @Query('type') String? type, // created, assigned
    @Query('status') String? status,
  });

  @GET('${ApiConstants.substitutions}/{id}')
  Future<Substitution> getSubstitutionById(@Path('id') String substitutionId);

  @POST(ApiConstants.substitutions)
  Future<Substitution> createSubstitution(@Body() Map<String, dynamic> substitutionData);

  @PUT('${ApiConstants.substitutions}/{id}')
  Future<Substitution> updateSubstitution(
    @Path('id') String substitutionId,
    @Body() Map<String, dynamic> substitutionData,
  );

  @PUT('${ApiConstants.substitutions}/{id}/approve')
  Future<Substitution> approveSubstitution(
    @Path('id') String substitutionId,
    @Body() Map<String, dynamic> approvalData,
  );

  @PUT('${ApiConstants.substitutions}/{id}/reject')
  Future<Substitution> rejectSubstitution(
    @Path('id') String substitutionId,
    @Body() Map<String, dynamic> rejectionData,
  );

  @DELETE('${ApiConstants.substitutions}/{id}')
  Future<void> deleteSubstitution(@Path('id') String substitutionId);

  // Request Management (On-duty & Leave)
  @GET(ApiConstants.onDutyRequests)
  Future<List<Request>> getOnDutyRequests({
    @Query('student_id') String? studentId,
    @Query('section_id') String? sectionId,
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET(ApiConstants.leaveRequests)
  Future<List<Request>> getLeaveRequests({
    @Query('student_id') String? studentId,
    @Query('section_id') String? sectionId,
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/api/v1/requests')
  Future<List<Request>> getAllRequests({
    @Query('type') String? type, // onduty, leave
    @Query('student_id') String? studentId,
    @Query('section_id') String? sectionId,
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/api/v1/requests/my')
  Future<List<Request>> getMyRequests({
    @Query('type') String? type,
    @Query('status') String? status,
    @Query('limit') int? limit,
    @Query('offset') int? offset,
  });

  @GET('/api/v1/requests/pending-approval')
  Future<List<Request>> getPendingApprovalRequests({
    @Query('type') String? type,
  });

  @GET('/api/v1/requests/{id}')
  Future<Request> getRequestById(@Path('id') String requestId);

  @POST(ApiConstants.onDutyRequests)
  Future<Request> createOnDutyRequest(@Body() Map<String, dynamic> requestData);

  @POST(ApiConstants.leaveRequests)
  Future<Request> createLeaveRequest(@Body() Map<String, dynamic> requestData);

  @PUT('/api/v1/requests/{id}')
  Future<Request> updateRequest(
    @Path('id') String requestId,
    @Body() Map<String, dynamic> requestData,
  );

  @PUT('/api/v1/requests/{id}/approve')
  Future<Request> approveRequest(
    @Path('id') String requestId,
    @Body() Map<String, dynamic> approvalData,
  );

  @PUT('/api/v1/requests/{id}/reject')
  Future<Request> rejectRequest(
    @Path('id') String requestId,
    @Body() Map<String, dynamic> rejectionData,
  );

  @DELETE('/api/v1/requests/{id}')
  Future<void> deleteRequest(@Path('id') String requestId);

  // Request Statistics
  @GET('/api/v1/requests/stats')
  Future<StatsResponse> getRequestStats({
    @Query('type') String? type,
    @Query('period') String? period, // today, week, month
  });

  // Substitution Statistics
  @GET('${ApiConstants.substitutions}/stats')
  Future<StatsResponse> getSubstitutionStats({
    @Query('period') String? period,
  });
}
