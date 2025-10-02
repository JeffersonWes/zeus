import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/models/auth_models.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/auth_api_service.dart';
import '../../data/repositories/auth_repository.dart';

// Auth API Service Provider
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  return AuthApiService(DioClient.instance);
});

// Auth Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiService = ref.watch(authApiServiceProvider);
  return AuthRepository(apiService);
});

// Auth State Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _initializeAuth();
  }

  // Initialize authentication state
  Future<void> _initializeAuth() async {
    debugPrint('Auth: Initializing authentication...');
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      final authState = await _repository.autoLogin();
      debugPrint('Auth: Auto-login result: ${authState.status}, user: ${authState.user?.name}');
      state = authState;
    } catch (e) {
      debugPrint('Auth initialization error: $e');
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Failed to initialize authentication',
      );
    }
  }

  // Login with email and password
  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    if (state.isLoading) return;

    state = state.copyWith(status: AuthStatus.loading);

    try {
      // Validate input
      if (!_repository.isValidEmail(email)) {
        throw Exception('Please enter a valid email address');
      }

      if (password.isEmpty) {
        throw Exception('Password cannot be empty');
      }

      final request = LoginRequest(
        email: email.trim().toLowerCase(),
        password: password,
        rememberMe: rememberMe,
      );

      final response = await _repository.login(request);

      debugPrint('Login successful: ${response.user.name} (${response.user.role})');
      debugPrint('Access token received: ${response.accessToken.substring(0, 20)}...');
      
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: response.user,
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        errorMessage: null,
      );
      
      debugPrint('Auth state updated: ${state.status}, user: ${state.user?.name}, role: ${state.user?.role}');
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Register new user
  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
    String? departmentId,
    String? sectionId,
    String? employeeId,
    String? studentId,
    int? year,
  }) async {
    if (state.isLoading) return;

    state = state.copyWith(status: AuthStatus.loading);

    try {
      // Validate input
      if (!_repository.isValidEmail(email)) {
        throw Exception('Please enter a valid email address');
      }

      if (name.trim().isEmpty) {
        throw Exception('Name cannot be empty');
      }

      if (!_repository.isPasswordStrong(password)) {
        throw Exception('Password must be at least 8 characters with uppercase, lowercase, numbers, and special characters');
      }

      final request = RegisterRequest(
        email: email.trim().toLowerCase(),
        password: password,
        name: name.trim(),
        role: role,
        phone: phone?.trim(),
        departmentId: departmentId,
        sectionId: sectionId,
        employeeId: employeeId?.trim(),
        studentId: studentId?.trim(),
        year: year,
      );

      final response = await _repository.register(request);

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: response.user,
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  // Refresh current user data
  Future<void> refreshUser() async {
    if (!state.isAuthenticated) return;

    try {
      final user = await _repository.getCurrentUser();
      state = state.copyWith(user: user);
    } catch (e) {
      debugPrint('Refresh user error: $e');
      // Don't change auth status for user refresh errors
    }
  }

  // Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isLoading) return;

    try {
      if (!_repository.isPasswordStrong(newPassword)) {
        throw Exception('New password must be at least 8 characters with uppercase, lowercase, numbers, and special characters');
      }

      final request = ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await _repository.changePassword(request);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Forgot password
  Future<void> forgotPassword(String email) async {
    try {
      if (!_repository.isValidEmail(email)) {
        throw Exception('Please enter a valid email address');
      }

      final request = ForgotPasswordRequest(email: email.trim().toLowerCase());
      await _repository.forgotPassword(request);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Reset password
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      if (!_repository.isPasswordStrong(newPassword)) {
        throw Exception('Password must be at least 8 characters with uppercase, lowercase, numbers, and special characters');
      }

      final request = ResetPasswordRequest(
        token: token,
        newPassword: newPassword,
      );

      await _repository.resetPassword(request);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Biometric authentication methods
  Future<bool> isBiometricAvailable() async {
    return await _repository.isBiometricAvailable();
  }

  Future<bool> authenticateWithBiometrics() async {
    if (!state.biometricEnabled) return false;

    try {
      final isAuthenticated = await _repository.authenticateWithBiometrics();
      
      if (isAuthenticated) {
        // Auto-login after successful biometric authentication
        final authState = await _repository.autoLogin();
        if (authState.isAuthenticated) {
          state = authState;
          return true;
        }
      }
      
      return false;
    } catch (e) {
      debugPrint('Biometric authentication error: $e');
      return false;
    }
  }

  Future<void> enableBiometric(bool enable) async {
    await _repository.enableBiometric(enable);
    state = state.copyWith(biometricEnabled: enable);
  }

  // Clear error state
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(
        status: state.user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated,
        errorMessage: null,
      );
    }
  }

  // Validate password strength
  Map<String, bool> validatePassword(String password) {
    return _repository.validatePassword(password);
  }

  // Check if email is valid
  bool isValidEmail(String email) {
    return _repository.isValidEmail(email);
  }
}

// Biometric Provider
final biometricProvider = FutureProvider<BiometricInfo>((ref) async {
  final repository = ref.watch(authRepositoryProvider);
  
  final isAvailable = await repository.isBiometricAvailable();
  final availableTypes = await repository.getAvailableBiometrics();
  
  return BiometricInfo(
    isAvailable: isAvailable,
    availableTypes: availableTypes,
  );
});

class BiometricInfo {
  final bool isAvailable;
  final List availableTypes;

  BiometricInfo({
    required this.isAvailable,
    required this.availableTypes,
  });
}

// Current User Provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});

// User Role Provider
final userRoleProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.role;
});

// Authentication Status Provider
final authStatusProvider = Provider<AuthStatus>((ref) {
  final authState = ref.watch(authProvider);
  return authState.status;
});

// Is Authenticated Provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isAuthenticated;
});

// Is Loading Provider
final isLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isLoading;
});

// Error Message Provider
final authErrorProvider = Provider<String?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.errorMessage;
});

// Has Error Provider
final hasAuthErrorProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.hasError;
});
