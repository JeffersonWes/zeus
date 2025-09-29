import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:open_file/open_file.dart';

/// Service for opening files with default system applications
class FileOpenerService {
  /// Open a file with the default system application
  /// Returns true if successful, false otherwise
  static Future<bool> openFile(String filePath) async {
    try {
      final file = File(filePath);
      
      // Check if file exists
      if (!await file.exists()) {
        debugPrint('FileOpener: File does not exist at $filePath');
        return false;
      }

      // Open file with default app
      final result = await OpenFile.open(filePath);
      
      if (result.type == ResultType.done) {
        debugPrint('FileOpener: File opened successfully');
        return true;
      } else {
        debugPrint('FileOpener: Failed to open file - ${result.message}');
        return false;
      }
    } catch (e) {
      debugPrint('FileOpener: Error opening file: $e');
      return false;
    }
  }

  /// Get a user-friendly error message based on the result type
  static String getErrorMessage(ResultType type) {
    switch (type) {
      case ResultType.noAppToOpen:
        return 'No app found to open this file type';
      case ResultType.fileNotFound:
        return 'File not found';
      case ResultType.permissionDenied:
        return 'Permission denied to open file';
      case ResultType.error:
        return 'Error opening file';
      default:
        return 'Unable to open file';
    }
  }

  /// Check if a file can be opened (exists and has read permission)
  static Future<bool> canOpenFile(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      debugPrint('FileOpener: Error checking file: $e');
      return false;
    }
  }

  /// Get file extension
  static String getFileExtension(String filePath) {
    return filePath.split('.').last.toLowerCase();
  }

  /// Check if file type is supported
  static bool isSupportedFileType(String filePath) {
    final extension = getFileExtension(filePath);
    const supportedExtensions = [
      'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx',
      'txt', 'jpg', 'jpeg', 'png', 'gif', 'mp4', 'mp3',
      'zip', 'rar', 'csv', 'html', 'xml', 'json',
    ];
    return supportedExtensions.contains(extension);
  }
}

/// Note: Add to pubspec.yaml:
/// dependencies:
///   open_file: ^3.3.2
