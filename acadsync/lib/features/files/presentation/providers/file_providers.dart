import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/file_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/providers/file_providers.dart';

class MyFilesFilters {
  final String? type;
  final String? visibility;

  const MyFilesFilters({this.type, this.visibility});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyFilesFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          visibility == other.visibility;

  @override
  int get hashCode => Object.hash(type, visibility);
}

/// Provider to fetch files uploaded by the current user (teacher).
final myFilesProvider = FutureProvider.family<List<FileModel>, MyFilesFilters>((ref, filters) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getMyFiles(
    type: filters.type,
    visibility: filters.visibility,
  );
});

/// Provider to fetch files shared with the current teacher.
final sharedFilesProvider = FutureProvider<List<FileModel>>((ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getSharedFiles();
});

/// Provider to fetch a single file detail by ID.
final fileByIdProvider = FutureProvider.family<FileModel, String>((ref, fileId) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getFileById(fileId);
});

/// Provider to resolve uploader name when not included in file payload.
final fileUploaderNameProvider = FutureProvider.family<String?, String>((ref, userId) async {
  if (userId.isEmpty || userId == 'unknown') {
    return null;
  }

  final authRepository = ref.watch(authRepositoryProvider);

  try {
    final user = await authRepository.getUserById(userId);
    return user.name;
  } catch (e) {
    return null;
  }
});
