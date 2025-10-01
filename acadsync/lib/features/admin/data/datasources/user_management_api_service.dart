import 'dart:io';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/api_response_models.dart';

part 'user_management_api_service.g.dart';

@RestApi()
abstract class UserManagementApiService {
  factory UserManagementApiService(Dio dio) = _UserManagementApiService;

  /// Get all users with optional filters
  @GET(ApiConstants.users)
  Future<ListMapResponse> getUsers({
    @Query('role') String? role,
    @Query('department_id') String? departmentId,
    @Query('section_id') String? sectionId,
    @Query('search') String? search,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// Get user by ID
  @GET('${ApiConstants.users}/{id}')
  Future<MapResponse> getUserById(@Path('id') String id);

  /// Create new user
  @POST(ApiConstants.users)
  Future<MapResponse> createUser(@Body() Map<String, dynamic> userData);

  /// Update user
  @PUT('${ApiConstants.users}/{id}')
  Future<MapResponse> updateUser(
    @Path('id') String id,
    @Body() Map<String, dynamic> userData,
  );

  /// Delete user
  @DELETE('${ApiConstants.users}/{id}')
  Future<void> deleteUser(@Path('id') String id);

  /// Bulk create users
  @POST('${ApiConstants.users}/bulk')
  Future<BulkOperationResponse> bulkCreateUsers(
    @Body() Map<String, dynamic> bulkData,
  );

  /// Reset user password (admin only)
  @POST('${ApiConstants.users}/{id}/reset-password')
  Future<MapResponse> resetUserPassword(
    @Path('id') String id,
    @Body() Map<String, dynamic> passwordData,
  );
}
