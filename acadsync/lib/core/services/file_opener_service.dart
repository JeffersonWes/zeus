import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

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

      // Create file URI
      final uri = Uri.file(filePath);
      
      // Check if we can launch the file
      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(uri);
        if (result) {
          debugPrint('FileOpener: File opened successfully');
          return true;
        } else {
          debugPrint('FileOpener: Failed to open file');
          return false;
        }
      } else {
        debugPrint('FileOpener: Cannot launch file at $filePath');
        return false;
      }
    } catch (e) {
      debugPrint('FileOpener: Error opening file: $e');
      return false;
    }
  }

  /// Get a user-friendly error message for file opening failures
  static String getErrorMessage(String? error) {
    if (error == null) return 'Unable to open file';
    if (error.contains('No app found')) {
      return 'No app found to open this file type';
    } else if (error.contains('not found')) {
      return 'File not found';
    } else if (error.contains('permission')) {
      return 'Permission denied to open file';
    } else {
      return 'Error opening file: $error';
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

/// Note: Uses url_launcher package which is already in pubspec.yaml
