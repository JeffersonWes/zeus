import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:universal_io/io.dart' show Platform;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/file_model.dart';
import '../../../../core/services/download_manager.dart';
import '../../../../core/services/file_opener_service.dart';
import '../../data/providers/student_dashboard_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../files/data/providers/file_providers.dart';
import '../../../files/presentation/providers/file_providers.dart'
    as file_presentation_providers;
import '../widgets/dashboard_card.dart';

class StudentFilesScreen extends ConsumerStatefulWidget {
  const StudentFilesScreen({super.key});

  @override
  ConsumerState<StudentFilesScreen> createState() => _StudentFilesScreenState();
}

class _StudentFilesScreenState extends ConsumerState<StudentFilesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedType;
  String? _selectedVisibility;
  bool _sharedOnly = false;
  String _sortOption = 'recent';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final hasSection = user?.profile?.sectionId != null;
    final hasDepartment = user?.profile?.departmentId != null;

    final query = _searchController.text.trim();
    String? visibility = _sharedOnly ? null : _selectedVisibility;

    if (visibility == 'section' && !hasSection) {
      visibility = null;
    } else if (visibility == 'department' && !hasDepartment) {
      visibility = null;
    }

    final filters = StudentFilesFilters(
      type: _selectedType,
      visibility: visibility,
      onlyShared: _sharedOnly,
      sectionId: user?.profile?.sectionId,
      departmentId: user?.profile?.departmentId,
    );

    final searchParams = StudentFileSearchParams(query: query, filters: filters);
    final filesAsync = query.isNotEmpty
        ? ref.watch(studentFileSearchProvider(searchParams))
        : ref.watch(studentFilesProvider(filters));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Files'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (query.isNotEmpty) {
                ref.invalidate(studentFileSearchProvider(searchParams));
              } else {
                ref.invalidate(studentFilesProvider(filters));
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/upload-file'),
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.defaultPadding,
              AppConstants.defaultPadding,
              AppConstants.defaultPadding,
              8,
            ),
            child: Column(
              children: [
                _buildSearchField(),
                const SizedBox(height: 12),
                _buildFilterRow(
                  hasSection,
                  hasDepartment,
                  sectionName: user?.profile?.sectionName,
                  departmentName: user?.profile?.departmentName,
                ),
                const SizedBox(height: 12),
                _buildAdditionalFilters(),
              ],
            ),
          ),
          Expanded(
            child: filesAsync.when(
              data: (files) {
                if (files.isEmpty) {
                  return _buildEmptyState();
                }

                final sorted = [...files];
                _sortFiles(sorted);

                return RefreshIndicator(
                  onRefresh: () async {
                    if (query.isNotEmpty) {
                      final provider = studentFileSearchProvider(searchParams);
                      ref.invalidate(provider);
                      await ref.read(provider.future);
                    } else {
                      final provider = studentFilesProvider(filters);
                      ref.invalidate(provider);
                      await ref.read(provider.future);
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    itemCount: sorted.length,
                    itemBuilder: (context, index) {
                      final file = sorted[index];
                      return _buildFileCard(file);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  _buildErrorState(error.toString(), filters, searchParams),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search files... ',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.trim().isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    _searchController.clear();
                  });
                },
              )
            : null,
        border: const OutlineInputBorder(),
      ),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => setState(() {}),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildFilterRow(
    bool hasSection,
    bool hasDepartment, {
    String? sectionName,
    String? departmentName,
  }) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String?>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Type',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            isExpanded: true,
            items: const [
              DropdownMenuItem<String?>(value: null, child: Text('All types')),
              DropdownMenuItem<String?>(value: 'assignment', child: Text('Assignments')),
              DropdownMenuItem<String?>(value: 'document', child: Text('Documents')),
              DropdownMenuItem<String?>(value: 'note', child: Text('Notes')),
              DropdownMenuItem<String?>(value: 'resource', child: Text('Resources')),
            ],
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String?>(
            value: _selectedVisibility,
            decoration: const InputDecoration(
              labelText: 'Visibility',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            isExpanded: true,
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('All')),
              const DropdownMenuItem<String?>(value: 'public', child: Text('Public')),
              DropdownMenuItem<String?>(
                value: 'section',
                enabled: hasSection,
                child: Text(
                  hasSection
                      ? 'Section (${sectionName?.isNotEmpty == true ? sectionName : 'My Section'})'
                      : 'Section (N/A)',
                ),
              ),
              DropdownMenuItem<String?>(
                value: 'department',
                enabled: hasDepartment,
                child: Text(
                  hasDepartment
                      ? 'Dept (${departmentName?.isNotEmpty == true ? departmentName : 'My Department'})'
                      : 'Dept (N/A)',
                ),
              ),
              const DropdownMenuItem<String?>(value: 'private', child: Text('Private')),
            ],
            onChanged: (value) {
              if (value == 'section' && !hasSection) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Section visibility requires a section assignment. Showing all files instead.'),
                  ),
                );
                return;
              }

              if (value == 'department' && !hasDepartment) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Department visibility requires a department assignment. Showing all files instead.'),
                  ),
                );
                return;
              }

              setState(() {
                _selectedVisibility = value;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalFilters() {
    return Row(
      children: [
        FilterChip(
          label: const Text('Shared with me'),
          selected: _sharedOnly,
          onSelected: (value) {
            setState(() {
              _sharedOnly = value;
            });
          },
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _sortOption,
            decoration: const InputDecoration(
              labelText: 'Sort By',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'recent', child: Text('Most Recent')),
              DropdownMenuItem(value: 'name', child: Text('Name')),
              DropdownMenuItem(value: 'size', child: Text('File Size')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _sortOption = value;
                });
              }
            },
          ),
        ),
      ],
    );
  }

  void _sortFiles(List<FileModel> files) {
    switch (_sortOption) {
      case 'name':
        files.sort((a, b) => a.originalName.toLowerCase().compareTo(b.originalName.toLowerCase()));
        break;
      case 'size':
        files.sort((b, a) => a.size.compareTo(b.size));
        break;
      default:
        files.sort((b, a) => a.createdAt.compareTo(b.createdAt));
    }
  }

  Widget _buildFileCard(FileModel file) {
    final theme = Theme.of(context);
    final fallbackName = _fallbackUploaderName(file.uploadedById);
    final uploaderAsync = file.uploadedByName.isNotEmpty
        ? null
        : ref.watch(
            file_presentation_providers.fileUploaderNameProvider(file.uploadedById),
          );
    final uploaderName = file.uploadedByName.isNotEmpty
        ? file.uploadedByName
        : uploaderAsync?.maybeWhen(
              data: (name) => name?.isNotEmpty == true ? name! : fallbackName,
              loading: () => 'Loading…',
              orElse: () => fallbackName,
            ) ??
            fallbackName;
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _fileIcon(file.mimeType, file.name),
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.originalName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Uploaded by $uploaderName • ${_formatDate(file.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(file.visibility.toUpperCase()),
                backgroundColor: theme.colorScheme.surfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _buildMetaRow(Icons.folder_outlined, file.type.toUpperCase()),
              _buildMetaRow(Icons.straighten, file.formattedSize),
              if (file.sectionId != null)
                _buildMetaRow(Icons.class_outlined, 'Section'),
              if (file.departmentId != null)
                _buildMetaRow(Icons.apartment_outlined, 'Department'),
              _buildMetaRow(Icons.download_outlined, '${file.downloadCount} downloads'),
            ],
          ),
          if (file.description?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              file.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (file.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: file.tags
                  .map((tag) => Chip(
                        label: Text(tag),
                        avatar: const Icon(Icons.tag, size: 14),
                      ))
                  .toList(),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () => _downloadAndOpenFile(context, file),
                  icon: const Icon(Icons.download),
                  label: const Text('Download'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _openFileInBrowser(file),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(IconData icon, String label) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: const [
        DashboardCard(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.folder_open, size: 48, color: Colors.blueGrey),
                  SizedBox(height: 12),
                  Text('No files found'),
                  SizedBox(height: 4),
                  Text('Upload a new file or adjust your filters.'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(
    String message,
    StudentFilesFilters filters,
    StudentFileSearchParams searchParams,
  ) {
    final query = searchParams.query.trim();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'An unexpected error occurred. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                if (query.isNotEmpty) {
                  final provider = studentFileSearchProvider(searchParams);
                  ref.invalidate(provider);
                  await ref.read(provider.future);
                } else {
                  final provider = studentFilesProvider(filters);
                  ref.invalidate(provider);
                  await ref.read(provider.future);
                }
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _fileIcon(String mimeType, String name) {
    final extension = name.split('.').last.toLowerCase();
    if (mimeType.startsWith('image/') || AppConstants.allowedImageTypes.contains(extension)) {
      return Icons.image;
    }
    if (mimeType.startsWith('video/') || AppConstants.allowedVideoTypes.contains(extension)) {
      return Icons.videocam;
    }
    if (AppConstants.allowedDocumentTypes.contains(extension)) {
      return Icons.insert_drive_file;
    }
    return Icons.upload_file;
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  Future<void> _downloadAndOpenFile(BuildContext context, FileModel file) async {
    final url = file.url;
    if (url.isEmpty) {
      _showSnack('File URL is unavailable.');
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) {
      _showSnack('Invalid file URL.');
      return;
    }

    if (kIsWeb) {
      await _openFileInBrowser(file);
      return;
    }

    if (!kIsWeb && (Platform.isAndroid || Platform.isLinux || Platform.isWindows)) {
      final hasPermission = await _ensureStoragePermission();
      if (!hasPermission) {
        _showSnack('Storage permission is required to download files.');
        return;
      }
    }

    final downloadManager = ref.read(downloadManagerProvider);
    final repository = ref.read(fileRepositoryProvider);
    final progressNotifier = ValueNotifier<double?>(null);
    final fileName = file.originalName.isNotEmpty ? file.originalName : file.name;

    Future<void>? dialogFuture;

    try {
      dialogFuture = showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return ValueListenableBuilder<double?>(
            valueListenable: progressNotifier,
            builder: (context, value, _) {
              final percent = value != null ? (value * 100).clamp(0, 100).toStringAsFixed(0) : null;
              return AlertDialog(
                title: const Text('Downloading file'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(value: value),
                    const SizedBox(height: 12),
                    Text(percent != null ? '$percent%' : 'Preparing download...'),
                  ],
                ),
              );
            },
          );
        },
      );

      final savedPath = await downloadManager.downloadFile(
        url: uri.toString(),
        fileName: fileName,
        fileId: file.id,
        onProgress: (received, total) {
          if (total > 0) {
            progressNotifier.value = received / total;
          }
        },
      );

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      await dialogFuture;

      try {
        await repository.incrementDownloadCount(file.id);
      } catch (e) {
        debugPrint('Failed to increment download count: $e');
      }

      final opened = await FileOpenerService.openFile(savedPath);
      if (!opened) {
        _showSnack('File downloaded to $savedPath');
      } else {
        _showSnack('File opened successfully.');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      if (dialogFuture != null) {
        await dialogFuture;
      }
      _showSnack('Failed to download file. Please try again.');
      debugPrint('Download error: $e');
    } finally {
      progressNotifier.dispose();
    }
  }

  Future<void> _openFileInBrowser(FileModel file) async {
    if (file.url.isEmpty) {
      _showSnack('File URL is unavailable.');
      return;
    }

    final uri = Uri.tryParse(file.url);
    if (uri == null) {
      _showSnack('Invalid file URL.');
      return;
    }

    final launched = await launchUrl(
      uri,
      mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
    );

    if (!launched) {
      _showSnack('Unable to open file link.');
    }
  }

  Future<bool> _ensureStoragePermission() async {
    if (kIsWeb || Platform.isIOS || Platform.isMacOS) {
      return true;
    }

    final status = await Permission.storage.status;
    if (status.isGranted) {
      return true;
    }

    final result = await Permission.storage.request();
    if (result.isGranted) {
      return true;
    }

    if (result.isPermanentlyDenied) {
      await openAppSettings();
    }
    return false;
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _fallbackUploaderName(String uploaderId) {
    if (uploaderId.isEmpty || uploaderId == 'unknown') {
      return 'Unknown';
    }
    final prefix = uploaderId.length > 8 ? '${uploaderId.substring(0, 8)}…' : uploaderId;
    return 'ID $prefix';
  }
}

