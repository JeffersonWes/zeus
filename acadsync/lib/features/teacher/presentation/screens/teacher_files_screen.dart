import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/file_model.dart';
import '../../../../core/services/download_manager.dart';
import '../../../../core/services/gcs_service.dart';
import '../../../../core/widgets/download_progress_dialog.dart';
import '../../../files/data/providers/file_providers.dart' as data_providers;
import '../../../files/presentation/providers/file_providers.dart';

class TeacherFilesScreen extends ConsumerStatefulWidget {
  const TeacherFilesScreen({super.key});

  @override
  ConsumerState<TeacherFilesScreen> createState() => _TeacherFilesScreenState();
}

class _TeacherFilesScreenState extends ConsumerState<TeacherFilesScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filters = MyFilesFilters(type: _selectedCategory);
    final filesAsync = ref.watch(myFilesProvider(filters));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Files'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _selectedCategory = value == 'all' ? null : value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'all', child: Text('All Files')),
              PopupMenuItem(value: 'notes', child: Text('Notes')),
              PopupMenuItem(value: 'assignments', child: Text('Assignments')),
              PopupMenuItem(value: 'materials', child: Text('Study Materials')),
              PopupMenuItem(value: 'other', child: Text('Other')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedCategory != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(_selectedCategory!.toUpperCase()),
                onDeleted: () => setState(() => _selectedCategory = null),
              ),
            ),
          Expanded(
            child: filesAsync.when(
              data: (files) {
                if (files.isEmpty) {
                  return _buildEmptyState(theme);
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(myFilesProvider(filters));
                    await ref.read(myFilesProvider(filters).future);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    itemCount: files.length,
                    itemBuilder: (context, index) => _buildFileCard(theme, files[index]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _buildErrorState(theme, filters, error),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/upload-file'),
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload File'),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No files yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Upload files to share with students',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, MyFilesFilters filters, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $error', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.invalidate(myFilesProvider(filters)),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildFileCard(ThemeData theme, FileModel file) {
    final color = _getFileColor(file.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getFileIcon(file.type), color: color),
        ),
        title: Text(
          file.originalName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Uploaded ${DateFormat('MMM dd, yyyy').format(file.createdAt)} • ${file.formattedSize}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Chip(
                    label: Text(file.type.toUpperCase()),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  Chip(
                    label: Text(file.visibility.toUpperCase()),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  if (file.sectionId != null)
                    Chip(
                      avatar: const Icon(Icons.class_, size: 16),
                      label: const Text('Section Share'),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  if (file.departmentId != null)
                    Chip(
                      avatar: const Icon(Icons.apartment_outlined, size: 16),
                      label: const Text('Department Share'),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  if (file.description?.isNotEmpty == true)
                    Text(
                      file.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleFileAction(value, file),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'download', child: Row(children: [Icon(Icons.download), SizedBox(width: 8), Text('Download')])),
            PopupMenuItem(value: 'share', child: Row(children: [Icon(Icons.share), SizedBox(width: 8), Text('Share')])),
            PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
          ],
        ),
      ),
    );
  }

  IconData _getFileIcon(String type) {
    switch (type.toLowerCase()) {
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
      case 'rar':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileColor(String type) {
    switch (type.toLowerCase()) {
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
      case 'zip':
      case 'rar':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  void _handleFileAction(String action, FileModel file) {
    switch (action) {
      case 'download':
        _downloadFile(file);
        break;
      case 'share':
        _showShareDialog(file);
        break;
      case 'delete':
        _showDeleteDialog(file);
        break;
    }
  }

  void _showShareDialog(FileModel file) {
    final controller = TextEditingController();
    String permission = 'read';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share File'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'User ID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: permission,
              items: const [
                DropdownMenuItem(value: 'read', child: Text('Read')),
                DropdownMenuItem(value: 'write', child: Text('Write')),
              ],
              onChanged: (value) {
                if (value != null) permission = value;
              },
              decoration: const InputDecoration(
                labelText: 'Permission',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _shareFile(file, controller.text.trim(), permission);
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareFile(FileModel file, String userId, String permission) async {
    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a user ID.')),
      );
      return;
    }

    final repository = ref.read(data_providers.fileRepositoryProvider);
    try {
      await repository.shareFile(file.id, {
        'share_with_user_id': userId,
        'permission': permission,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File shared with $userId')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share file: $error')),
      );
    }
  }
  void _showDeleteDialog(FileModel file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to delete "${file.originalName}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteFile(file);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteFile(FileModel file) async {
    final repository = ref.read(data_providers.fileRepositoryProvider);
    try {
      await repository.deleteFile(file.id);
      ref.invalidate(myFilesProvider(MyFilesFilters(type: _selectedCategory)));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${file.originalName} deleted'), backgroundColor: Colors.red),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete file: $error')),
      );
    }
  }

  Future<void> _downloadFile(FileModel file) async {
    final downloadManager = ref.read(downloadManagerProvider);
    final repository = ref.read(data_providers.fileRepositoryProvider);
    final gcsService = GCSService();
    final navigator = Navigator.of(context, rootNavigator: true);

    try {
      showDownloadProgressDialog(
        context: context,
        fileId: file.id,
        fileName: file.originalName,
      );

      final downloadUrl = await gcsService.getDownloadUrl(file.id);
      final savePath = await downloadManager.downloadFile(
        url: downloadUrl,
        fileName: file.originalName,
        fileId: file.id,
      );

      await repository.incrementDownloadCount(file.id);

      if (!mounted) return;
      if (navigator.canPop()) navigator.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File downloaded to: $savePath')),
      );
    } catch (error) {
      if (navigator.canPop()) navigator.pop();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download: $error')),
      );
    }
  }
}
