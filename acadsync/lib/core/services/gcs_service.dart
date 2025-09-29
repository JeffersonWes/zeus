import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import '../network/dio_client.dart';

/// Service for handling Google Cloud Storage file operations
/// Uses pre-signed URLs for secure upload/download
class GCSService {
  final Dio _dio;

  GCSService() : _dio = DioClient.instance;

  /// Get pre-signed URL for file upload
  /// Returns upload URL and file metadata
  Future<UploadUrlResponse> getUploadUrl({
    required String fileName,
    required String fileType,
    required int fileSize,
    required String category,
    String? description,
    List<String>? sharedWithSections,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/files/upload-url',
        data: {
          'file_name': fileName,
          'file_type': fileType,
          'file_size': fileSize,
          'category': category,
          if (description != null) 'description': description,
          if (sharedWithSections != null) 'shared_with_sections': sharedWithSections,
        },
      );

      return UploadUrlResponse.fromJson(response.data);
    } catch (e) {
      debugPrint('GCS: Error getting upload URL: $e');
      rethrow;
    }
  }

  /// Upload file to GCS using pre-signed URL
  /// Provides progress callback
  Future<void> uploadFile({
    required String uploadUrl,
    required File file,
    required String contentType,
    Function(int sent, int total)? onProgress,
  }) async {
    try {
      final fileBytes = await file.readAsBytes();
      
      final uploadDio = Dio(); // Separate Dio instance for GCS upload
      
      await uploadDio.put(
        uploadUrl,
        data: fileBytes,
        options: Options(
          headers: {
            'Content-Type': contentType,
            'Content-Length': fileBytes.length.toString(),
          },
          validateStatus: (status) => status! < 400,
        ),
        onSendProgress: onProgress,
      );

      debugPrint('GCS: File uploaded successfully');
    } catch (e) {
      debugPrint('GCS: Error uploading file: $e');
      rethrow;
    }
  }

  /// Confirm upload completion to backend
  /// This updates the database with file metadata
  Future<void> confirmUpload({
    required String fileId,
  }) async {
    try {
      await _dio.post('/api/v1/files/$fileId/confirm-upload');
      debugPrint('GCS: Upload confirmed');
    } catch (e) {
      debugPrint('GCS: Error confirming upload: $e');
      rethrow;
    }
  }

  /// Get pre-signed URL for file download
  Future<String> getDownloadUrl(String fileId) async {
    try {
      final response = await _dio.get('/api/v1/files/$fileId/download-url');
      return response.data['download_url'] as String;
    } catch (e) {
      debugPrint('GCS: Error getting download URL: $e');
      rethrow;
    }
  }

  /// Download file from GCS using pre-signed URL
  /// Saves to specified path with progress callback
  Future<void> downloadFile({
    required String downloadUrl,
    required String savePath,
    Function(int received, int total)? onProgress,
  }) async {
    try {
      final downloadDio = Dio(); // Separate Dio instance for GCS download
      
      await downloadDio.download(
        downloadUrl,
        savePath,
        onReceiveProgress: onProgress,
      );

      debugPrint('GCS: File downloaded successfully to $savePath');
    } catch (e) {
      debugPrint('GCS: Error downloading file: $e');
      rethrow;
    }
  }

  /// Complete upload workflow: get URL, upload, confirm
  Future<String> uploadFileComplete({
    required File file,
    required String category,
    String? description,
    List<String>? sharedWithSections,
    Function(int sent, int total)? onProgress,
  }) async {
    try {
      // Get file metadata
      final fileName = path.basename(file.path);
      final fileSize = await file.length();
      final fileType = _getFileType(fileName);

      // Step 1: Get pre-signed upload URL
      final uploadResponse = await getUploadUrl(
        fileName: fileName,
        fileType: fileType,
        fileSize: fileSize,
        category: category,
        description: description,
        sharedWithSections: sharedWithSections,
      );

      // Step 2: Upload to GCS
      await uploadFile(
        uploadUrl: uploadResponse.uploadUrl,
        file: file,
        contentType: _getContentType(fileType),
        onProgress: onProgress,
      );

      // Step 3: Confirm upload
      await confirmUpload(fileId: uploadResponse.fileId);

      return uploadResponse.fileId;
    } catch (e) {
      debugPrint('GCS: Complete upload failed: $e');
      rethrow;
    }
  }

  /// Complete download workflow: get URL, download
  Future<String> downloadFileComplete({
    required String fileId,
    required String savePath,
    Function(int received, int total)? onProgress,
  }) async {
    try {
      // Step 1: Get pre-signed download URL
      final downloadUrl = await getDownloadUrl(fileId);

      // Step 2: Download from GCS
      await downloadFile(
        downloadUrl: downloadUrl,
        savePath: savePath,
        onProgress: onProgress,
      );

      return savePath;
    } catch (e) {
      debugPrint('GCS: Complete download failed: $e');
      rethrow;
    }
  }

  /// Helper: Get file type from filename
  String _getFileType(String fileName) {
    final extension = path.extension(fileName).toLowerCase();
    return extension.isNotEmpty ? extension.substring(1) : 'unknown';
  }

  /// Helper: Get content type for file
  String _getContentType(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'xls':
      case 'xlsx':
        return 'application/vnd.ms-excel';
      case 'ppt':
      case 'pptx':
        return 'application/vnd.ms-powerpoint';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'txt':
        return 'text/plain';
      case 'zip':
        return 'application/zip';
      default:
        return 'application/octet-stream';
    }
  }
}

/// Response from upload URL request
class UploadUrlResponse {
  final String uploadUrl;
  final String fileId;
  final String fileName;

  UploadUrlResponse({
    required this.uploadUrl,
    required this.fileId,
    required this.fileName,
  });

  factory UploadUrlResponse.fromJson(Map<String, dynamic> json) {
    return UploadUrlResponse(
      uploadUrl: json['upload_url'] as String,
      fileId: json['file_id'] as String,
      fileName: json['file_name'] as String,
    );
  }
}
