import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../datasources/file_api_service.dart';
import '../repositories/file_repository.dart';

final fileApiServiceProvider = Provider<FileApiService>((ref) {
  return FileApiService(DioClient.instance);
});

final fileRepositoryProvider = Provider<FileRepository>((ref) {
  final apiService = ref.watch(fileApiServiceProvider);
  return FileRepository(apiService);
});
