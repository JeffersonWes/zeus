import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/file_model.dart';
import '../../../../core/models/api_response_models.dart';

part 'file_api_service.g.dart';

@RestApi()
abstract class FileApiService {
  factory FileApiService(Dio dio, {String baseUrl}) = _FileApiService;

  // File Management
  @GET(ApiConstants.files)
  Future<FileListResponse> getFiles({
    @Query('type') String? type,
    @Query('visibility') String? visibility,
    @Query('section_id') String? sectionId,
    @Query('department_id') String? departmentId,
    @Query('uploaded_by') String? uploadedBy,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('${ApiConstants.files}/my')
  Future<FileListResponse> getMyFiles({
    @Query('type') String? type,
    @Query('visibility') String? visibility,
  });

  @GET('${ApiConstants.files}/shared')
  Future<FileListResponse> getSharedFiles({
    @Query('type') String? type,
  });

  @GET('${ApiConstants.files}/{id}')
  Future<FileModel> getFileById(@Path('id') String fileId);

  @GET('${ApiConstants.downloadUrl}/{key}')
  @DioResponseType(ResponseType.bytes)
  Future<HttpResponse<List<int>>> downloadFile(@Path('key') String fileKey);

  // File Upload Flow
  @POST(ApiConstants.uploadUrl)
  Future<UploadUrlResponse> getUploadUrl(@Body() Map<String, dynamic> uploadRequest);

  @POST(ApiConstants.files)
  Future<FileModel> createFileRecord(@Body() Map<String, dynamic> fileData);

  @PUT('${ApiConstants.files}/{id}')
  Future<FileModel> updateFile(
    @Path('id') String fileId,
    @Body() Map<String, dynamic> fileData,
  );

  @DELETE('${ApiConstants.files}/{id}')
  Future<void> deleteFile(@Path('id') String fileId);

  // File Sharing
  @POST('${ApiConstants.files}/{id}/share')
  Future<MapResponse> shareFile(
    @Path('id') String fileId,
    @Body() Map<String, dynamic> shareData,
  );

  @DELETE('${ApiConstants.files}/{id}/unshare')
  Future<void> unshareFile(@Path('id') String fileId);

  // File Categories and Tags
  @GET('${ApiConstants.files}/categories')
  Future<List<String>> getFileCategories();

  @GET('${ApiConstants.files}/tags')
  Future<List<String>> getFileTags();

  // File Statistics
  @GET('${ApiConstants.files}/stats')
  Future<StatsResponse> getFileStats();

  @PUT('${ApiConstants.files}/{id}/download-count')
  Future<void> incrementDownloadCount(@Path('id') String fileId);

  // Bulk Operations
  @POST('${ApiConstants.files}/bulk-delete')
  Future<BulkOperationResponse> bulkDeleteFiles(@Body() List<String> fileIds);

  @POST('${ApiConstants.files}/bulk-share')
  Future<BulkOperationResponse> bulkShareFiles(
    @Body() Map<String, dynamic> bulkShareData,
  );

  // File Search
  @GET('${ApiConstants.files}/search')
  Future<FileListResponse> searchFiles({
    @Query('q') required String query,
    @Query('type') String? type,
    @Query('visibility') String? visibility,
    @Query('section_id') String? sectionId,
    @Query('department_id') String? departmentId,
  });
}
