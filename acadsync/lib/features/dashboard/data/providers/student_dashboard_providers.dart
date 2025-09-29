import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/file_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../files/data/providers/file_providers.dart';

class StudentFilesFilters {
  final String? type;
  final String? visibility;
  final bool onlyShared;

  const StudentFilesFilters({
    this.type,
    this.visibility,
    this.onlyShared = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentFilesFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          visibility == other.visibility &&
          onlyShared == other.onlyShared;

  @override
  int get hashCode => type.hashCode ^ visibility.hashCode ^ onlyShared.hashCode;
}

final studentFilesProvider = FutureProvider.family<List<FileModel>, StudentFilesFilters>((ref, filters) async {
  final repository = ref.watch(fileRepositoryProvider);
  final user = ref.watch(currentUserProvider);

  if (filters.onlyShared) {
    return repository.getSharedFiles(type: filters.type);
  }

  final sectionId = user?.profile?.sectionId;
  final departmentId = user?.profile?.departmentId;

  return repository.getFiles(
    type: filters.type,
    visibility: filters.visibility,
    sectionId: sectionId,
    departmentId: departmentId,
  );
});

final studentRecentFilesProvider = FutureProvider<List<FileModel>>((ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getMyFiles();
});

final studentFileSearchProvider = FutureProvider.family<List<FileModel>, String>((ref, query) async {
  final repository = ref.watch(fileRepositoryProvider);
  if (query.trim().isEmpty) {
    return repository.getMyFiles();
  }
  return repository.searchFiles(query: query.trim());
});
