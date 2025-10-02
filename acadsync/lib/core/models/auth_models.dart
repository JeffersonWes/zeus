import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'user_model.dart';

part 'auth_models.g.dart';

@JsonSerializable()
class LoginRequest extends Equatable {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginRequest({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) => _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);

  @override
  List<Object?> get props => [email, password, rememberMe];
}

@JsonSerializable()
class RegisterRequest extends Equatable {
  final String email;
  final String password;
  @JsonKey(name: 'full_name')
  final String name;
  final String role;
  final String? phone;
  @JsonKey(name: 'department_id')
  final String? departmentId;
  @JsonKey(name: 'section_id')
  final String? sectionId;
  @JsonKey(name: 'employee_id')
  final String? employeeId;
  @JsonKey(name: 'student_id')
  final String? studentId;
  final int? year;

  const RegisterRequest({
    required this.email,
    required this.password,
    required this.name,
    required this.role,
    this.phone,
    this.departmentId,
    this.sectionId,
    this.employeeId,
    this.studentId,
    this.year,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) => _$RegisterRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);

  @override
  List<Object?> get props => [
        email,
        password,
        name,
        role,
        phone,
        departmentId,
        sectionId,
        employeeId,
        studentId,
        year,
      ];
}

@JsonSerializable()
class AuthResponse extends Equatable {
  @JsonKey(name: 'token')
  final String accessToken;
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  final User user;
  final DateTime? expiresAt;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Handle backend response format
    if (json.containsKey('success') && json['success'] == true) {
      return AuthResponse(
        accessToken: json['token'] as String,
        refreshToken: json['refresh_token'] as String? ?? '',
        user: User.fromJson(json['user'] as Map<String, dynamic>),
        expiresAt: null,
      );
    }
    // Handle direct response format
    return _$AuthResponseFromJson(json);
  }
  
  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);

  @override
  List<Object?> get props => [accessToken, refreshToken, user, expiresAt];
}

@JsonSerializable()
class RefreshTokenRequest extends Equatable {
  final String refreshToken;

  const RefreshTokenRequest({
    required this.refreshToken,
  });

  factory RefreshTokenRequest.fromJson(Map<String, dynamic> json) => _$RefreshTokenRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshTokenRequestToJson(this);

  @override
  List<Object?> get props => [refreshToken];
}

@JsonSerializable()
class TokenResponse extends Equatable {
  final String accessToken;
  final String? refreshToken;
  final DateTime expiresAt;

  const TokenResponse({
    required this.accessToken,
    this.refreshToken,
    required this.expiresAt,
  });

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    // Handle backend response format
    if (json.containsKey('success') && json['success'] == true) {
      return TokenResponse(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String?,
        expiresAt: DateTime.now().add(const Duration(minutes: 15)), // Default expiry
      );
    }
    // Handle direct response format
    return _$TokenResponseFromJson(json);
  }
  
  Map<String, dynamic> toJson() => _$TokenResponseToJson(this);

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt];
}

@JsonSerializable()
class LogoutRequest extends Equatable {
  @JsonKey(name: 'refresh_token')
  final String refreshToken;

  const LogoutRequest({
    required this.refreshToken,
  });

  factory LogoutRequest.fromJson(Map<String, dynamic> json) => _$LogoutRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LogoutRequestToJson(this);

  @override
  List<Object?> get props => [refreshToken];
}

@JsonSerializable()
class ChangePasswordRequest extends Equatable {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
  });

  factory ChangePasswordRequest.fromJson(Map<String, dynamic> json) => _$ChangePasswordRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordRequestToJson(this);

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

@JsonSerializable()
class ForgotPasswordRequest extends Equatable {
  final String email;

  const ForgotPasswordRequest({
    required this.email,
  });

  factory ForgotPasswordRequest.fromJson(Map<String, dynamic> json) => _$ForgotPasswordRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ForgotPasswordRequestToJson(this);

  @override
  List<Object?> get props => [email];
}

@JsonSerializable()
class ResetPasswordRequest extends Equatable {
  final String token;
  final String newPassword;

  const ResetPasswordRequest({
    required this.token,
    required this.newPassword,
  });

  factory ResetPasswordRequest.fromJson(Map<String, dynamic> json) => _$ResetPasswordRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ResetPasswordRequestToJson(this);

  @override
  List<Object?> get props => [token, newPassword];
}

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final String? accessToken;
  final String? refreshToken;
  final String? errorMessage;
  final bool biometricEnabled;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.accessToken,
    this.refreshToken,
    this.errorMessage,
    this.biometricEnabled = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? accessToken,
    String? refreshToken,
    String? errorMessage,
    bool? biometricEnabled,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      errorMessage: errorMessage ?? this.errorMessage,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null && accessToken != null;
  bool get isLoading => status == AuthStatus.loading;
  bool get hasError => status == AuthStatus.error && errorMessage != null;

  @override
  List<Object?> get props => [
        status,
        user,
        accessToken,
        refreshToken,
        errorMessage,
        biometricEnabled,
      ];
}
