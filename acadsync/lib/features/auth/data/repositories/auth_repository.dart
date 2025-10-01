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

  // Login with email and password
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _apiService.login(request);
      
      debugPrint('Login API response - User: ${response.user.toJson()}');
      debugPrint('Login API response - Tokens: ${response.accessToken.substring(0, 20)}..., ${response.refreshToken.substring(0, 20)}...');
      
      // Save tokens securely
      await StorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      
      // Save user session
      await StorageService.saveUserSession(response.user.toJson());

      if (request.rememberMe) {
        await StorageService.setRememberedEmail(request.email);
      } else {
        await StorageService.clearRememberedEmail();
      }
      
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      debugPrint('Login parsing error: $e');
      debugPrint('Stack trace: $stackTrace');
      throw Exception('Failed to parse login response: $e');
    }
  }

  // Register new user
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _apiService.register(request);
      
      // Save tokens securely
      await StorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      
      // Save user session
      await StorageService.saveUserSession(response.user.toJson());

      await StorageService.setRememberedEmail(request.email);
      
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Refresh access token
  Future<TokenResponse> refreshToken() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken == null) {
        throw Exception('No refresh token available');
      }

      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final response = await _apiService.refreshToken(request);
      
      // Update tokens
      await StorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken ?? refreshToken,
      );
      
      return response;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Refresh token is invalid, logout user
        await logout();
        throw Exception('Session expired. Please login again.');
      }
      throw _handleDioError(e);
    }
  }

  // Get current user profile
  Future<User> getCurrentUser() async {
    try {
      final user = await _apiService.getCurrentUser();
      
      // Update cached user data
      await StorageService.saveUserSession(user.toJson());
      
      return user;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Get user by ID
  Future<User> getUserById(String userId) async {
    try {
      return await _apiService.getUserById(userId);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken != null) {
        // Call logout API to invalidate tokens on server
        await _apiService.logout(LogoutRequest(refreshToken: refreshToken));
      }
    } catch (e) {
      // Continue with local logout even if API call fails
      debugPrint('Logout API call failed: $e');
    } finally {
      // Clear all local data
      await StorageService.clearUserSession();
    }
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final accessToken = await StorageService.getAccessToken();
    final userData = await StorageService.getUserSession();
    
    return accessToken != null && userData != null;
  }

  // Get cached user data
  Future<User?> getCachedUser() async {
    final userData = await StorageService.getUserSession();
    if (userData == null) {
      debugPrint('No cached user data found');
      return null;
    }
    
    try {
      debugPrint('Cached user data: $userData');
      return User.fromJson(userData);
    } catch (e, stackTrace) {
      debugPrint('Error parsing cached user data: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('Raw user data: $userData');
      return null;
    }
  }

  // Change password
  Future<void> changePassword(ChangePasswordRequest request) async {
    try {
      await _apiService.changePassword(request);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Forgot password
  Future<void> forgotPassword(ForgotPasswordRequest request) async {
    try {
      await _apiService.forgotPassword(request);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Reset password
  Future<void> resetPassword(ResetPasswordRequest request) async {
    try {
      await _apiService.resetPassword(request);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Biometric Authentication
  Future<bool> isBiometricAvailable() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (e) {
      debugPrint('Error checking biometric availability: $e');
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('Error getting available biometrics: $e');
      return [];
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      if (!StorageService.getBiometricEnabled()) {
        return false;
      }

      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access AcadSync',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      return isAuthenticated;
    } catch (e) {
      debugPrint('Biometric authentication error: $e');
      return false;
    }
  }

  Future<void> enableBiometric(bool enable) async {
    await StorageService.setBiometricEnabled(enable);
  }

  // Token validation and auto-refresh
  Future<bool> isTokenValid() async {
    final accessToken = await StorageService.getAccessToken();
    if (accessToken == null) return false;

    try {
      // Try to decode the token and check expiry
      final parts = accessToken.split('.');
      if (parts.length != 4) return false; // Paseto v4 has 4 parts

      // For Paseto tokens, we'll make a simple API call to validate
      await getCurrentUser();
      return true;
    } catch (e) {
      // Token might be expired, try to refresh
      try {
        await refreshToken();
        return true;
      } catch (refreshError) {
        debugPrint('Token refresh failed: $refreshError');
        return false;
      }
    }
  }

  // Auto-login with stored credentials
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

  // Handle Dio errors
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

  // Validate email format
  bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);
  }

  // Validate password strength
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
