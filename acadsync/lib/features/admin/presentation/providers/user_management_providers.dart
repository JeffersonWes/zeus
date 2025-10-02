import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/user_management_api_service.dart';
import '../../data/repositories/user_management_repository.dart';

// API Service Provider
final userManagementApiServiceProvider = Provider<UserManagementApiService>((ref) {
  return UserManagementApiService(DioClient.instance);
});

// Repository Provider
final userManagementRepositoryProvider = Provider<UserManagementRepository>((ref) {
  final apiService = ref.watch(userManagementApiServiceProvider);
  return UserManagementRepository(apiService);
});

// Users List Provider with filters
final usersListProvider = FutureProvider.family<List<User>, UserFilters>((ref, filters) async {
  final repository = ref.watch(userManagementRepositoryProvider);
  return repository.getUsers(
    role: filters.role,
    departmentId: filters.departmentId,
    sectionId: filters.sectionId,
    search: filters.search,
    page: filters.page,
    limit: filters.limit,
  );
});

// User by ID Provider
final userByIdProvider = FutureProvider.family<User, String>((ref, userId) async {
  final repository = ref.watch(userManagementRepositoryProvider);
  return repository.getUserById(userId);
});

// User Statistics Provider
final userStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(userManagementRepositoryProvider);
  return repository.getUserStats();
});

// Users by Role Provider
final usersByRoleProvider = FutureProvider.family<List<User>, String>((ref, role) async {
  final repository = ref.watch(userManagementRepositoryProvider);
  return repository.getUsersByRole(role);
});

// Search Users Provider
final searchUsersProvider = FutureProvider.family<List<User>, SearchQuery>((ref, query) async {
  final repository = ref.watch(userManagementRepositoryProvider);
  return repository.searchUsers(
    query: query.query,
    role: query.role,
    limit: query.limit,
  );
});

// User Management State Notifier
final userManagementNotifierProvider = 
    StateNotifierProvider<UserManagementNotifier, UserManagementState>((ref) {
  final repository = ref.watch(userManagementRepositoryProvider);
  return UserManagementNotifier(repository);
});

class UserManagementNotifier extends StateNotifier<UserManagementState> {
  final UserManagementRepository _repository;

  UserManagementNotifier(this._repository) : super(const UserManagementState());

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? departmentId,
    String? sectionId,
    String? employeeId,
    String? studentId,
    int? year,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _repository.createUser(
        name: name,
        email: email,
        password: password,
        role: role,
        departmentId: departmentId,
        sectionId: sectionId,
        employeeId: employeeId,
        studentId: studentId,
        year: year,
      );
      
      state = state.copyWith(
        isLoading: false,
        lastCreatedUser: user,
        successMessage: 'User created successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateUser({
    required String id,
    String? name,
    String? email,
    String? role,
    String? departmentId,
    String? sectionId,
    String? employeeId,
    String? studentId,
    int? year,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _repository.updateUser(
        id: id,
        name: name,
        email: email,
        role: role,
        departmentId: departmentId,
        sectionId: sectionId,
        employeeId: employeeId,
        studentId: studentId,
        year: year,
      );
      
      state = state.copyWith(
        isLoading: false,
        lastUpdatedUser: user,
        successMessage: 'User updated successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteUser(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _repository.deleteUser(id);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'User deleted successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> bulkDeleteUsers(List<String> userIds) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final result = await _repository.bulkDeleteUsers(userIds);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Deleted ${result['successful']} users successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> resetPassword(String userId, String newPassword) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _repository.resetUserPassword(userId, newPassword);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Password reset successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> exportUsers({
    String? role,
    String? departmentId,
    String? sectionId,
    String? search,
    int limit = 1000,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final users = await _repository.getUsers(
        role: role,
        departmentId: departmentId,
        sectionId: sectionId,
        search: search,
        limit: limit,
      );

      final csvContent = _generateCsv(users);
      final filePath = await _saveCsvContent(csvContent);
      final directory = File(filePath).parent.path;

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Users exported to ${p.basename(filePath)} (saved in $directory)',
      );
    } catch (e) {
      debugPrint('UserManagement: Error exporting users: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to export users: $e',
      );
    }
  }

  Future<void> updateUserStatus(String userId, bool isActive) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _repository.updateUserStatus(userId, isActive);
      
      state = state.copyWith(
        isLoading: false,
        lastUpdatedUser: user,
        successMessage: 'User status updated successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      successMessage: null,
      error: null,
    );
  }

  String _generateCsv(List<User> users) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Full Name,Email,Role,Department,Section,Year,Status,Created At');

    for (final user in users) {
      final row = [
        user.id,
        user.name,
        user.email,
        user.role,
        user.profile?.departmentName ?? '',
        user.profile?.sectionName ?? '',
        user.profile?.year ?? '',
        _formatStatus(user.isActive),
        user.createdAt?.toIso8601String() ?? '',
      ];

      buffer.writeln(row.map(_escapeCsvValue).join(','));
    }

    return buffer.toString();
  }

  String _escapeCsvValue(String value) {
    final needsEscaping = value.contains(',') || value.contains('"') || value.contains('\n');
    var sanitized = value.replaceAll('"', '""');
    if (needsEscaping) {
      sanitized = '"$sanitized"';
    }
    return sanitized;
  }

  String _formatStatus(bool? isActive) {
    if (isActive == null) {
      return '';
    }
    return isActive ? 'Active' : 'Inactive';
  }

  Future<String> _saveCsvContent(String content) async {
    final directory = await _getExportDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final filename = 'acadsync_users_$timestamp.csv';
    final file = File(p.join(directory.path, filename));
    await file.writeAsString(content, encoding: utf8);
    return file.path;
  }

  Future<Directory> _getExportDirectory() async {
    if (Platform.isAndroid) {
      final directory = Directory('/storage/emulated/0/Download/AcadSync');
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return directory;
    }

    if (Platform.isIOS) {
      final documents = await getApplicationDocumentsDirectory();
      final downloads = Directory(p.join(documents.path, 'Downloads', 'AcadSync'));
      if (!await downloads.exists()) {
        await downloads.create(recursive: true);
      }
      return downloads;
    }

    final downloads = await getDownloadsDirectory();
    if (downloads != null) {
      final directory = Directory(p.join(downloads.path, 'AcadSync'));
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return directory;
    }

    final temp = await getTemporaryDirectory();
    final fallback = Directory(p.join(temp.path, 'AcadSync'));
    if (!await fallback.exists()) {
      await fallback.create(recursive: true);
    }
    return fallback;
  }
}

// State classes
class UserManagementState {
  final bool isLoading;
  final String? error;
  final String? successMessage;
  final User? lastCreatedUser;
  final User? lastUpdatedUser;

  const UserManagementState({
    this.isLoading = false,
    this.error,
    this.successMessage,
    this.lastCreatedUser,
    this.lastUpdatedUser,
  });

  UserManagementState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
    User? lastCreatedUser,
    User? lastUpdatedUser,
  }) {
    return UserManagementState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
      lastCreatedUser: lastCreatedUser ?? this.lastCreatedUser,
      lastUpdatedUser: lastUpdatedUser ?? this.lastUpdatedUser,
    );
  }
}

class UserFilters {
  final String? role;
  final String? departmentId;
  final String? sectionId;
  final String? search;
  final int? page;
  final int? limit;

  const UserFilters({
    this.role,
    this.departmentId,
    this.sectionId,
    this.search,
    this.page,
    this.limit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserFilters &&
          runtimeType == other.runtimeType &&
          role == other.role &&
          departmentId == other.departmentId &&
          sectionId == other.sectionId &&
          search == other.search &&
          page == other.page &&
          limit == other.limit;

  @override
  int get hashCode =>
      role.hashCode ^
      departmentId.hashCode ^
      sectionId.hashCode ^
      search.hashCode ^
      page.hashCode ^
      limit.hashCode;
}

class SearchQuery {
  final String query;
  final String? role;
  final int? limit;

  const SearchQuery({
    required this.query,
    this.role,
    this.limit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchQuery &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          role == other.role &&
          limit == other.limit;

  @override
  int get hashCode => query.hashCode ^ role.hashCode ^ limit.hashCode;
}
