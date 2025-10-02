import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/auth_models.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/services/storage_service.dart';
import '../datasources/auth_api_service.dart';

class AuthRepository {
  final AuthApiService _apiService;
  final LocalAuthentication _localAuth = LocalAuthentication();

  AuthRepository(this._apiService);

  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _apiService.login(request);
      await StorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await StorageService.saveUserSession(response.user.toJson());
      if (request.rememberMe) {
        await StorageService.setRememberedEmail(request.email);
      } else {
        await StorageService.clearRememberedEmail();
      }
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _apiService.register(request);
      await StorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await StorageService.saveUserSession(response.user.toJson());
      await StorageService.setRememberedEmail(request.email);
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<TokenResponse> refreshToken() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken == null) {
        throw Exception('No refresh token available');
      }
      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final response = await _apiService.refreshToken(request);
      await StorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken ?? refreshToken,
      );
      return response;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await logout();
        throw Exception('Session expired. Please login again.');
      }
      throw _handleDioError(e);
    }
  }

  Future<User> getCurrentUser() async {
    try {
      final user = await _apiService.getCurrentUser();
      await StorageService.saveUserSession(user.toJson());
      return user;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<User> getUserById(String userId) async {
    try {
      return await _apiService.getUserById(userId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken != null) {
        await _apiService.logout(LogoutRequest(refreshToken: refreshToken));
      }
    } catch (e) {
      debugPrint('Logout API call failed: $e');
    } finally {
      await StorageService.clearUserSession();
    }
  }

  Future<bool> isAuthenticated() async {
    final accessToken = await StorageService.getAccessToken();
    final userData = await StorageService.getUserSession();
    return accessToken != null && userData != null;
  }

  Future<User?> getCachedUser() async {
    final userData = await StorageService.getUserSession();
    if (userData == null) return null;
    try {
      return User.fromJson(userData);
    } catch (e) {
      debugPrint('Error parsing cached user data: $e');
      return null;
    }
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    try {
      await _apiService.changePassword(request);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    try {
      await _apiService.forgotPassword(request);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> resetPassword(ResetPasswordRequest request) async {
    try {
      await _apiService.resetPassword(request);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<bool> isBiometricAvailable() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (e) {
      debugPrint('Biometric availability check error: $e');
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('Get available biometrics error: $e');
      return [];
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      if (!StorageService.getBiometricEnabled()) return false;
      return await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access AcadSync',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (e) {
      debugPrint('Biometric authentication error: $e');
      return false;
    }
  }

  Future<void> enableBiometric(bool enable) async {
    await StorageService.setBiometricEnabled(enable);
  }

  Future<bool> isTokenValid() async {
    final accessToken = await StorageService.getAccessToken();
    if (accessToken == null) return false;
    try {
      final parts = accessToken.split('.');
      if (parts.length != 4) return false;
      await getCurrentUser();
      return true;
    } catch (_) {
      try {
        await refreshToken();
        return true;
      } catch (refreshError) {
        debugPrint('Token refresh failed: $refreshError');
        return false;
      }
    }
  }

  Future<AuthState> autoLogin() async {
    try {
      final isAuth = await isAuthenticated();
      if (!isAuth) {
        return const AuthState(status: AuthStatus.unauthenticated);
      }
      final isValid = await isTokenValid();
      if (!isValid) {
        await logout();
        return const AuthState(status: AuthStatus.unauthenticated);
      }
      final user = await getCachedUser();
      if (user == null) {
        await logout();
        return const AuthState(status: AuthStatus.unauthenticated);
      }
      final accessToken = await StorageService.getAccessToken();
      final refreshToken = await StorageService.getRefreshToken();
      return AuthState(
        status: AuthStatus.authenticated,
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
        biometricEnabled: StorageService.getBiometricEnabled(),
      );
    } catch (e) {
      debugPrint('Auto-login error: $e');
      return AuthState(
        status: AuthStatus.error,
        errorMessage: 'Failed to restore session: ${e.toString()}',
      );
    }
  }

  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        switch (statusCode) {
          case 400:
            return data?['message'] ?? 'Invalid request. Please check your input.';
          case 401:
            return 'Invalid credentials. Please check your email and password.';
          case 403:
            return 'Access denied. You don\'t have permission to perform this action.';
          case 404:
            return 'Service not found. Please try again later.';
          case 422:
            return data?['message'] ?? 'Validation error. Please check your input.';
          case 429:
            return 'Too many requests. Please try again later.';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return data?['message'] ?? 'An error occurred. Please try again.';
        }
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.unknown:
        if (error.error.toString().contains('SocketException')) {
          return 'No internet connection. Please check your network.';
        }
        return 'An unexpected error occurred. Please try again.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  Map<String, bool> validatePassword(String password) {
    return {
      'minLength': password.length >= AppConstants.minPasswordLength,
      'hasUppercase': password.contains(RegExp(r'[A-Z]')),
      'hasLowercase': password.contains(RegExp(r'[a-z]')),
      'hasDigits': password.contains(RegExp(r'[0-9]')),
      'hasSpecialChars': password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
    };
  }

  bool isPasswordStrong(String password) {
    final validation = validatePassword(password);
    return validation.values.every((isValid) => isValid);
  }
}
