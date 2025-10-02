import 'package:flutter/foundation.dart';
import '../../../../core/models/user_model.dart';
import '../datasources/user_management_api_service.dart';

class UserManagementRepository {
  final UserManagementApiService _apiService;

  UserManagementRepository(this._apiService);

  /// Get all users with filters
  Future<List<User>> getUsers({
    String? role,
    String? departmentId,
    String? sectionId,
    String? search,
    int? page,
    int? limit,
  }) async {
    try {
      final response = await _apiService.getUsers(
        role: role,
        departmentId: departmentId,
        sectionId: sectionId,
        search: search,
        page: page,
        limit: limit,
      );

      final users = (response.data as List?)
          ?.map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList() ?? [];

      debugPrint('UserManagement: Fetched ${users.length} users');
      return users;
    } catch (e) {
      debugPrint('UserManagement: Error fetching users: $e');
      rethrow;
    }
  }

  /// Get user by ID
  Future<User> getUserById(String id) async {
    try {
      final response = await _apiService.getUserById(id);
      return User.fromJson(response.data);
    } catch (e) {
      debugPrint('UserManagement: Error fetching user $id: $e');
      rethrow;
    }
  }

  /// Create new user
  Future<User> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? departmentId,
    String? sectionId,
    String? employeeId,
    String? studentId,
    int? year,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final userData = {
        'full_name': name,
        'email': email,
        'password': password,
        'role': role,
        if (departmentId != null) 'department_id': departmentId,
        if (sectionId != null) 'section_id': sectionId,
        if (employeeId != null) 'employee_id': employeeId,
        if (studentId != null) 'student_id': studentId,
        if (year != null) 'year': year,
        if (additionalData != null) ...additionalData,
      };

      final response = await _apiService.createUser(userData);
      // Backend returns user data directly, not wrapped in 'user' field
      final user = User.fromJson(response.data);
      
      debugPrint('UserManagement: Created user: ${user.name}');
      return user;
    } catch (e) {
      debugPrint('UserManagement: Error creating user: $e');
      rethrow;
    }
  }

  /// Update user
  Future<User> updateUser({
    required String id,
    String? name,
    String? email,
    String? role,
    String? departmentId,
    String? sectionId,
    String? employeeId,
    String? studentId,
    int? year,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final userData = <String, dynamic>{};

      if (name != null) userData['full_name'] = name;
      if (email != null) userData['email'] = email;
      if (role != null) userData['role'] = role;
      if (departmentId != null) userData['department_id'] = departmentId;
      if (sectionId != null) userData['section_id'] = sectionId;
      if (employeeId != null) userData['employee_id'] = employeeId;
      if (studentId != null) userData['student_id'] = studentId;
      if (year != null) userData['year'] = year;
      if (additionalData != null) userData.addAll(additionalData);

      final response = await _apiService.updateUser(id, userData);
      final user = User.fromJson(response.data);
      
      debugPrint('UserManagement: Updated user: ${user.name}');
      return user;
    } catch (e) {
      debugPrint('UserManagement: Error updating user $id: $e');
      rethrow;
    }
  }

  /// Delete user
  Future<void> deleteUser(String id) async {
    try {
      await _apiService.deleteUser(id);
      debugPrint('UserManagement: Deleted user: $id');
    } catch (e) {
      debugPrint('UserManagement: Error deleting user $id: $e');
      rethrow;
    }
  }

  /// Bulk create users
  Future<Map<String, dynamic>> bulkCreateUsers(List<Map<String, dynamic>> users) async {
    try {
      final response = await _apiService.bulkCreateUsers({'users': users});
      debugPrint('UserManagement: Bulk created ${response.successCount} users');
      return {
        'successful': response.successCount ?? 0,
        'failed': response.failureCount ?? 0,
        'errors': response.failedIds ?? [],
      };
    } catch (e) {
      debugPrint('UserManagement: Error bulk creating users: $e');
      rethrow;
    }
  }

  /// Bulk delete users
  Future<Map<String, dynamic>> bulkDeleteUsers(List<String> userIds) async {
    try {
      final response = await _apiService.bulkDeleteUsers({'user_ids': userIds});
      debugPrint('UserManagement: Bulk deleted ${response.successCount} users');
      return {
        'successful': response.successCount ?? 0,
        'failed': response.failureCount ?? 0,
        'errors': response.failedIds ?? [],
      };
    } catch (e) {
      debugPrint('UserManagement: Error bulk deleting users: $e');
      rethrow;
    }
  }

  /// Reset user password
  Future<void> resetUserPassword(String id, String newPassword) async {
    try {
      await _apiService.resetUserPassword(id, {'password': newPassword});
      debugPrint('UserManagement: Reset password for user: $id');
    } catch (e) {
      debugPrint('UserManagement: Error resetting password for $id: $e');
      rethrow;
    }
  }

  /// Update user status (activate/deactivate)
  Future<User> updateUserStatus(String id, bool isActive) async {
    try {
      final response = await _apiService.updateUserStatus(
        id,
        {'is_active': isActive},
      );

      Map<String, dynamic>? userData;
      final responseMap = _asJsonMap(response.data);

      if (responseMap != null) {
        final maybeUser = responseMap['user'];
        if (maybeUser is Map<String, dynamic>) {
          userData = maybeUser;
        } else {
          final maybeData = responseMap['data'];
          if (maybeData is Map<String, dynamic>) {
            userData = maybeData;
          }
        }
      }

      userData ??= await _fetchUserData(id);

      final user = User.fromJson(userData);
      debugPrint('UserManagement: Updated status for user: ${user.name}');
      return user;
    } catch (e) {
      debugPrint('UserManagement: Error updating status for $id: $e');
      rethrow;
    }
  }

  /// Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final response = await _apiService.getUserStats();
      return response.stats;
    } catch (e) {
      debugPrint('UserManagement: Error fetching user stats: $e');
      rethrow;
    }
  }

  /// Search users
  Future<List<User>> searchUsers({
    required String query,
    String? role,
    int? limit,
  }) async {
    try {
      final response = await _apiService.searchUsers(
        query: query,
        role: role,
        limit: limit,
      );

      final users = (response.data as List?)
          ?.map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList() ?? [];

      debugPrint('UserManagement: Found ${users.length} users for query: $query');
      return users;
    } catch (e) {
      debugPrint('UserManagement: Error searching users: $e');
      rethrow;
    }
  }

  /// Get users by role
  Future<List<User>> getUsersByRole(String role) async {
    try {
      final response = await _apiService.getUsersByRole(role);

      final users = (response.data as List?)
          ?.map((json) => User.fromJson(json as Map<String, dynamic>))
          .toList() ?? [];

      debugPrint('UserManagement: Fetched ${users.length} users with role: $role');
      return users;
    } catch (e) {
      debugPrint('UserManagement: Error fetching users by role: $e');
      rethrow;
    }
  }

  /// Assign role to user
  Future<User> assignRole(String userId, String role) async {
    try {
      final response = await _apiService.assignRole(userId, {'role': role});
      final user = User.fromJson(response.data);
      debugPrint('UserManagement: Assigned role $role to user: ${user.name}');
      return user;
    } catch (e) {
      debugPrint('UserManagement: Error assigning role: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _fetchUserData(String id) async {
    final response = await _apiService.getUserById(id);
    final map = _asJsonMap(response.data);
    if (map != null) {
      return map;
    }
    throw Exception('Unable to retrieve user details for $id');
  }

  Map<String, dynamic>? _asJsonMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      try {
        return Map<String, dynamic>.from(data);
      } catch (_) {
        // fallthrough to null
      }
    }
    return null;
  }
}
