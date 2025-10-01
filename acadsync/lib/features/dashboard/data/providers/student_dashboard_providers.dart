import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/file_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../files/data/providers/file_providers.dart';

class StudentFilesFilters {
  final String? type;
  final String? visibility;
  final bool onlyShared;
  final String? sectionId;
  final String? departmentId;

  const StudentFilesFilters({
    this.type,
    this.visibility,
    this.onlyShared = false,
    this.sectionId,
    this.departmentId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentFilesFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          visibility == other.visibility &&
          onlyShared == other.onlyShared &&
          sectionId == other.sectionId &&
          departmentId == other.departmentId;

  @override
  int get hashCode =>
      type.hashCode ^
      visibility.hashCode ^
      onlyShared.hashCode ^
      sectionId.hashCode ^
      departmentId.hashCode;
}

class StudentFileSearchParams {
  final String query;
  final StudentFilesFilters filters;

  const StudentFileSearchParams({
    required this.query,
    required this.filters,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentFileSearchParams &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          filters == other.filters;

  @override
  int get hashCode => query.hashCode ^ filters.hashCode;
}

final studentFilesProvider = FutureProvider.family<List<FileModel>, StudentFilesFilters>((ref, filters) async {
  final repository = ref.watch(fileRepositoryProvider);
  final user = ref.watch(currentUserProvider);

  try {
    if (filters.onlyShared) {
      return repository.getSharedFiles(type: filters.type);
    }

    final sectionId = filters.sectionId ?? user?.profile?.sectionId;
    final departmentId = filters.departmentId ?? user?.profile?.departmentId;

    return repository.getFiles(
      type: filters.type,
      visibility: filters.visibility,
      sectionId: sectionId,
      departmentId: departmentId,
    );
  } catch (e) {
    print('Error fetching files: $e');
    rethrow;
  }
});

final studentRecentFilesProvider = FutureProvider<List<FileModel>>((ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getMyFiles();
});

final studentFileSearchProvider =
    FutureProvider.family<List<FileModel>, StudentFileSearchParams>((ref, params) async {
  final repository = ref.watch(fileRepositoryProvider);
  final query = params.query.trim();
  final filters = params.filters;

  if (query.isEmpty) {
    if (filters.onlyShared) {
      return repository.getSharedFiles(type: filters.type);
    }
    return repository.getFiles(
      type: filters.type,
      visibility: filters.visibility,
      sectionId: filters.sectionId,
      departmentId: filters.departmentId,
    );
  }

  if (filters.onlyShared) {
    final sharedFiles = await repository.getSharedFiles(type: filters.type);
    final lower = query.toLowerCase();
    return sharedFiles
        .where((file) => file.originalName.toLowerCase().contains(lower))
        .toList();
  }

  return repository.searchFiles(
    query: query,
    type: filters.type,
    visibility: filters.visibility,
    sectionId: filters.sectionId,
    departmentId: filters.departmentId,
  );
});
