import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/gcs_service.dart';
import '../../../../core/services/download_manager.dart';
import '../../../../core/services/file_opener_service.dart';
import '../../../../core/widgets/download_progress_dialog.dart';
import '../providers/file_providers.dart';

class FileDetailScreen extends ConsumerWidget {
  final String fileId;

  const FileDetailScreen({super.key, required this.fileId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fileAsync = ref.watch(fileByIdProvider(fileId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('File Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _downloadFile(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share
            },
          ),
        ],
      ),
      body: fileAsync.when(
        data: (file) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // File Preview/Icon
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: _getFileColor(file.type).withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Icon(
                      _getFileIcon(file.type),
                      size: 80,
                      color: _getFileColor(file.type),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      file.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        file.category ?? 'Other',
                        style: TextStyle(
                          color: theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // File Information
                    _buildInfoSection(
                      context,
                      'File Information',
                      [
                        _buildInfoRow(Icons.insert_drive_file, 'File Type', file.type ?? 'Unknown'),
                        _buildInfoRow(Icons.data_usage, 'Size', _formatFileSize(file.size ?? 0)),
                        _buildInfoRow(
                          Icons.calendar_today,
                          'Uploaded',
                          DateFormat('MMM dd, yyyy hh:mm a').format(file.createdAt),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Uploader Information
                    _buildInfoSection(
                      context,
                      'Uploaded By',
                      [
                        _buildInfoRow(Icons.person, 'Name', file.uploaderName ?? 'Unknown'),
                        _buildInfoRow(Icons.badge, 'Role', file.uploaderRole ?? 'N/A'),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Description
                    if (file.description != null) ...[
                      _buildInfoSection(
                        context,
                        'Description',
                        [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              file.description!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Shared With
                    _buildInfoSection(
                      context,
                      'Shared With',
                      [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (file.sharedWithSections != null)
                                ...file.sharedWithSections!.map((section) => Chip(
                                      label: Text(section),
                                      avatar: const Icon(Icons.class_, size: 16),
                                    )),
                              if (file.sharedWithSections == null || file.sharedWithSections!.isEmpty)
                                const Text('Not shared with any sections'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Download Statistics
                    _buildInfoSection(
                      context,
                      'Statistics',
                      [
                        _buildInfoRow(
                          Icons.download,
                          'Downloads',
                          '${file.downloadCount ?? 0}',
                        ),
                        _buildInfoRow(
                          Icons.visibility,
                          'Views',
                          '${file.viewCount ?? 0}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // TODO: Implement download
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Downloading file...')),
                              );
                            },
                            icon: const Icon(Icons.download),
                            label: const Text('Download'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // TODO: Implement share
                            },
                            icon: const Icon(Icons.share),
                            label: const Text('Share'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(fileByIdProvider(fileId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFileIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      case 'zip':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'ppt':
      case 'pptx':
        return Colors.orange;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _downloadFile(BuildContext context, WidgetRef ref) async {
    try {
      final gcsService = GCSService();
      final downloadManager = ref.read(downloadManagerProvider);
      final fileAsync = await ref.read(fileByIdProvider(fileId).future);

      // Show progress dialog
      showDownloadProgressDialog(
        context: context,
        fileId: fileId,
        fileName: fileAsync.name,
      );

      // Get download URL from backend
      final downloadUrl = await gcsService.getDownloadUrl(fileId);

      // Download file
      final savePath = await downloadManager.downloadFile(
        url: downloadUrl,
        fileName: fileAsync.name,
        fileId: fileId,
      );

      // Close progress dialog
      if (context.mounted) {
        Navigator.pop(context);
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File downloaded to: $savePath'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                final success = await FileOpenerService.openFile(savePath);
                if (!success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Unable to open file'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close progress dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
