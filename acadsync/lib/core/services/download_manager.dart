import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Download Manager for handling file downloads with progress tracking
class DownloadManager {
  final Dio _dio = Dio();
  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, DownloadProgress> _progressMap = {};

  /// Download a file with progress tracking
  Future<String> downloadFile({
    required String url,
    required String fileName,
    String? fileId,
    Function(int received, int total)? onProgress,
  }) async {
    try {
      // Get downloads directory
      final directory = await _getDownloadDirectory();
      final savePath = path.join(directory.path, fileName);

      // Create cancel token for this download
      final cancelToken = CancelToken();
      if (fileId != null) {
        _cancelTokens[fileId] = cancelToken;
      }

      // Download file
      await _dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (fileId != null) {
            _progressMap[fileId] = DownloadProgress(
              received: received,
              total: total,
              progress: total > 0 ? received / total : 0,
              status: DownloadStatus.downloading,
            );
          }
          onProgress?.call(received, total);
        },
      );

      // Update status to completed
      if (fileId != null) {
        _progressMap[fileId] = DownloadProgress(
          received: _progressMap[fileId]?.total ?? 0,
          total: _progressMap[fileId]?.total ?? 0,
          progress: 1.0,
          status: DownloadStatus.completed,
          filePath: savePath,
        );
        _cancelTokens.remove(fileId);
      }

      debugPrint('Download: File saved to $savePath');
      return savePath;
    } catch (e) {
      if (fileId != null) {
        _progressMap[fileId] = DownloadProgress(
          received: 0,
          total: 0,
          progress: 0,
          status: DownloadStatus.failed,
          error: e.toString(),
        );
        _cancelTokens.remove(fileId);
      }
      debugPrint('Download: Error downloading file: $e');
      rethrow;
    }
  }

  /// Cancel a download
  void cancelDownload(String fileId) {
    final cancelToken = _cancelTokens[fileId];
    if (cancelToken != null && !cancelToken.isCancelled) {
      cancelToken.cancel('Download cancelled by user');
      _progressMap[fileId] = DownloadProgress(
        received: 0,
        total: 0,
        progress: 0,
        status: DownloadStatus.cancelled,
      );
      _cancelTokens.remove(fileId);
    }
  }

  /// Get download progress for a file
  DownloadProgress? getProgress(String fileId) {
    return _progressMap[fileId];
  }

  /// Check if a file is currently downloading
  bool isDownloading(String fileId) {
    return _cancelTokens.containsKey(fileId);
  }

  /// Clear completed downloads from progress map
  void clearCompleted() {
    _progressMap.removeWhere((key, value) => 
      value.status == DownloadStatus.completed ||
      value.status == DownloadStatus.failed ||
      value.status == DownloadStatus.cancelled
    );
  }

  /// Get platform-specific download directory
  Future<Directory> _getDownloadDirectory() async {
    if (Platform.isAndroid) {
      // For Android, use external storage downloads directory
      final directory = Directory('/storage/emulated/0/Download/AcadSync');
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return directory;
    } else if (Platform.isIOS) {
      // For iOS, use app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final downloadsDir = Directory('${directory.path}/Downloads');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }
      return downloadsDir;
    } else {
      // For other platforms, use downloads directory
      return await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    }
  }
}

/// Download progress information
class DownloadProgress {
  final int received;
  final int total;
  final double progress;
  final DownloadStatus status;
  final String? filePath;
  final String? error;

  DownloadProgress({
    required this.received,
    required this.total,
    required this.progress,
    required this.status,
    this.filePath,
    this.error,
  });

  String get progressPercentage => '${(progress * 100).toStringAsFixed(0)}%';
  
  String get receivedFormatted => _formatBytes(received);
  String get totalFormatted => _formatBytes(total);

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// Download status enum
enum DownloadStatus {
  downloading,
  completed,
  failed,
  cancelled,
}

/// Provider for download manager
final downloadManagerProvider = Provider<DownloadManager>((ref) {
  return DownloadManager();
});

/// Provider for download progress
final downloadProgressProvider = StateProvider.family<DownloadProgress?, String>((ref, fileId) {
  final manager = ref.watch(downloadManagerProvider);
  return manager.getProgress(fileId);
});
