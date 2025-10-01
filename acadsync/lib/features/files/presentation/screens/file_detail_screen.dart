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
            onPressed: () async {
              final file = await ref.read(fileByIdProvider(fileId).future);
              _downloadFile(context, ref, file);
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
                      file.originalName,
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
                        file.type.toUpperCase(),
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
                        _buildInfoRow(Icons.insert_drive_file, 'File Type', file.type),
                        _buildInfoRow(Icons.data_usage, 'Size', file.formattedSize),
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
                        _buildInfoRow(Icons.person, 'Name', file.uploadedByName),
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

                    // Visibility & Sharing
                    _buildInfoSection(
                      context,
                      'Visibility',
                      [
                        _buildInfoRow(Icons.visibility, 'Visibility', file.visibility.toUpperCase()),
                        if (file.sectionId != null)
                          _buildInfoRow(Icons.class_, 'Shared with Section', 'Yes'),
                        if (file.departmentId != null)
                          _buildInfoRow(Icons.apartment, 'Shared with Department', 'Yes'),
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
                          '${file.downloadCount}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _downloadFile(context, ref, file),
                            icon: const Icon(Icons.download),
                            label: const Text('Download'),
                            style: ElevatedButton.styleFrom(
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

  Future<void> _downloadFile(BuildContext context, WidgetRef ref, dynamic file) async {
    final gcsService = GCSService();
    final downloadManager = ref.read(downloadManagerProvider);
    final navigator = Navigator.of(context, rootNavigator: true);

    try {
      // Show progress dialog
      showDownloadProgressDialog(
        context: context,
        fileId: file.id,
        fileName: file.originalName,
      );

      // Get download URL from backend
      final downloadUrl = await gcsService.getDownloadUrl(file.id);

      // Download file
      final savePath = await downloadManager.downloadFile(
        url: downloadUrl,
        fileName: file.originalName,
        fileId: file.id,
      );

      // Close progress dialog
      if (!context.mounted) return;
      if (navigator.canPop()) navigator.pop();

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
    } catch (e) {
      if (navigator.canPop()) navigator.pop();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
