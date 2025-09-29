import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/file_model.dart';
import '../../data/providers/student_dashboard_providers.dart';
import '../widgets/dashboard_card.dart';

class StudentFilesScreen extends ConsumerStatefulWidget {
  const StudentFilesScreen({super.key});

  @override
  ConsumerState<StudentFilesScreen> createState() => _StudentFilesScreenState();
}

class _StudentFilesScreenState extends ConsumerState<StudentFilesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedType;
  String? _selectedVisibility = 'section';
  bool _sharedOnly = false;
  String _sortOption = 'recent';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final filters = StudentFilesFilters(
      type: _selectedType,
      visibility: _sharedOnly ? null : _selectedVisibility,
      onlyShared: _sharedOnly,
    );

    final searchProvider = studentFileSearchProvider(query);
    final filesProvider = studentFilesProvider(filters);

    final filesAsync = query.isNotEmpty
        ? ref.watch(searchProvider)
        : ref.watch(filesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Files'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (query.isNotEmpty) {
                ref.invalidate(searchProvider);
              } else {
                ref.invalidate(filesProvider);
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
                _buildFilterRow(),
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
                      ref.invalidate(searchProvider);
                      await ref.read(searchProvider.future);
                    } else {
                      ref.invalidate(filesProvider);
                      await ref.read(filesProvider.future);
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
              error: (error, stack) => _buildErrorState(error.toString(), filters, query),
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

  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String?>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Type',
              border: OutlineInputBorder(),
            ),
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
            ),
            items: const [
              DropdownMenuItem<String?>(value: null, child: Text('All visibility')),
              DropdownMenuItem<String?>(value: 'public', child: Text('Public')),
              DropdownMenuItem<String?>(value: 'section', child: Text('Section')),
              DropdownMenuItem<String?>(value: 'department', child: Text('Department')),
              DropdownMenuItem<String?>(value: 'private', child: Text('Private')),
            ],
            onChanged: (value) {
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
                      'Uploaded by ${file.uploadedByName} • ${_formatDate(file.createdAt)}',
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
            child: TextButton(
              onPressed: () => context.push('/file/${file.id}'),
              child: const Text('Open'),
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

  Widget _buildErrorState(String message, StudentFilesFilters filters, String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              if (query.isNotEmpty) {
                final provider = studentFileSearchProvider(query);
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
}
