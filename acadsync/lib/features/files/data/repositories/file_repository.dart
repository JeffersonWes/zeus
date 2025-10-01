import 'package:dio/dio.dart';

import '../../../../core/models/file_model.dart';
import '../../../../core/models/api_response_models.dart';
import '../datasources/file_api_service.dart';

class FileRepository {
  final FileApiService _apiService;

  FileRepository(this._apiService);

  Future<List<FileModel>> getFiles({
    String? type,
    String? visibility,
    String? sectionId,
    String? departmentId,
    String? uploadedBy,
    int? page,
    int? limit,
  }) async {
    try {
      final response = await _apiService.getFiles(
        type: type,
        visibility: visibility,
        sectionId: sectionId,
        departmentId: departmentId,
        uploadedBy: uploadedBy,
        page: page,
        limit: limit,
      );
      return response.files;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<FileModel>> getMyFiles({
    String? type,
    String? visibility,
  }) async {
    try {
      final response = await _apiService.getMyFiles(
        type: type,
        visibility: visibility,
      );
      return response.files;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<FileModel>> getSharedFiles({
    String? type,
  }) async {
    try {
      final response = await _apiService.getSharedFiles(type: type);
      return response.files;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<FileModel> getFileById(String fileId) async {
    try {
      return await _apiService.getFileById(fileId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<UploadUrlResponse> getUploadUrl(Map<String, dynamic> uploadRequest) async {
    try {
      return await _apiService.getUploadUrl(uploadRequest);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<FileModel> createFileRecord(Map<String, dynamic> fileData) async {
    try {
      return await _apiService.createFileRecord(fileData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<FileModel> updateFile(
    String fileId,
    Map<String, dynamic> fileData,
  ) async {
    try {
      return await _apiService.updateFile(fileId, fileData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteFile(String fileId) async {
    try {
      await _apiService.deleteFile(fileId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> shareFile(
    String fileId,
    Map<String, dynamic> shareData,
  ) async {
    try {
      final response = await _apiService.shareFile(fileId, shareData);
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> unshareFile(String fileId) async {
    try {
      await _apiService.unshareFile(fileId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<String>> getFileCategories() async {
    try {
      return await _apiService.getFileCategories();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<String>> getFileTags() async {
    try {
      return await _apiService.getFileTags();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getFileStats() async {
    try {
      final response = await _apiService.getFileStats();
      return response.stats;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> incrementDownloadCount(String fileId) async {
    try {
      await _apiService.incrementDownloadCount(fileId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BulkOperationResponse> bulkDeleteFiles(List<String> fileIds) async {
    try {
      return await _apiService.bulkDeleteFiles(fileIds);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BulkOperationResponse> bulkShareFiles(Map<String, dynamic> bulkShareData) async {
    try {
      return await _apiService.bulkShareFiles(bulkShareData);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<FileModel>> searchFiles({
    required String query,
    String? type,
    String? visibility,
    String? sectionId,
    String? departmentId,
  }) async {
    try {
      final response = await _apiService.searchFiles(
        query: query,
        type: type,
        visibility: visibility,
        sectionId: sectionId,
        departmentId: departmentId,
      );
      return response.files;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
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
            return data?['message'] ?? 'Invalid file data. Please review your input.';
          case 401:
            return 'Unauthorized. Please login again.';
          case 403:
            return 'Access denied. You do not have permission to access this file.';
          case 404:
            return 'File not found or no files available.';
          case 409:
            return data?['message'] ?? 'File already exists or conflicting metadata.';
          case 413:
            return 'File too large. Please select a smaller file.';
          case 422:
            return data?['message'] ?? 'Validation error. Please check file details.';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return data?['message'] ?? 'An unknown error occurred. Please try again.';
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
