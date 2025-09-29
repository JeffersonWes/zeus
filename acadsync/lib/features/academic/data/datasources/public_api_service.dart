import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/public_api_models.dart';

part 'public_api_service.g.dart';

@RestApi()
abstract class PublicApiService {
  factory PublicApiService(Dio dio, {String baseUrl}) = _PublicApiService;

  // Public Department Endpoints (No Authentication Required)
  @GET(ApiConstants.publicDepartments)
  Future<PublicDepartmentsResponse> getDepartments();

  // Public Section Endpoints (No Authentication Required)
  @GET(ApiConstants.publicSections)
  Future<PublicSectionsResponse> getSections({
    @Query('department_id') String? departmentId,
    @Query('year') int? year,
  });
}
