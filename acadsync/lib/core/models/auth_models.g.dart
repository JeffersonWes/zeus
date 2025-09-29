// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'LoginRequest',
      json,
      ($checkedConvert) {
        final val = LoginRequest(
          email: $checkedConvert('email', (v) => v as String),
          password: $checkedConvert('password', (v) => v as String),
          rememberMe:
              $checkedConvert('remember_me', (v) => v as bool? ?? false),
        );
        return val;
      },
      fieldKeyMap: const {'rememberMe': 'remember_me'},
    );

Map<String, dynamic> _$LoginRequestToJson(LoginRequest instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'remember_me': instance.rememberMe,
    };

RegisterRequest _$RegisterRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RegisterRequest',
      json,
      ($checkedConvert) {
        final val = RegisterRequest(
          email: $checkedConvert('email', (v) => v as String),
          password: $checkedConvert('password', (v) => v as String),
          name: $checkedConvert('full_name', (v) => v as String),
          role: $checkedConvert('role', (v) => v as String),
          phone: $checkedConvert('phone', (v) => v as String?),
          departmentId: $checkedConvert('department_id', (v) => v as String?),
          sectionId: $checkedConvert('section_id', (v) => v as String?),
          employeeId: $checkedConvert('employee_id', (v) => v as String?),
          studentId: $checkedConvert('student_id', (v) => v as String?),
          year: $checkedConvert('year', (v) => (v as num?)?.toInt()),
        );
        return val;
      },
      fieldKeyMap: const {
        'name': 'full_name',
        'departmentId': 'department_id',
        'sectionId': 'section_id',
        'employeeId': 'employee_id',
        'studentId': 'student_id'
      },
    );

Map<String, dynamic> _$RegisterRequestToJson(RegisterRequest instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'full_name': instance.name,
      'role': instance.role,
      'phone': instance.phone,
      'department_id': instance.departmentId,
      'section_id': instance.sectionId,
      'employee_id': instance.employeeId,
      'student_id': instance.studentId,
      'year': instance.year,
    };

AuthResponse _$AuthResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AuthResponse',
      json,
      ($checkedConvert) {
        final val = AuthResponse(
          accessToken: $checkedConvert('token', (v) => v as String),
          refreshToken: $checkedConvert('refresh_token', (v) => v as String),
          user: $checkedConvert(
              'user', (v) => User.fromJson(v as Map<String, dynamic>)),
          expiresAt: $checkedConvert('expires_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'accessToken': 'token',
        'refreshToken': 'refresh_token',
        'expiresAt': 'expires_at'
      },
    );

Map<String, dynamic> _$AuthResponseToJson(AuthResponse instance) =>
    <String, dynamic>{
      'token': instance.accessToken,
      'refresh_token': instance.refreshToken,
      'user': instance.user.toJson(),
      'expires_at': instance.expiresAt?.toIso8601String(),
    };

RefreshTokenRequest _$RefreshTokenRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RefreshTokenRequest',
      json,
      ($checkedConvert) {
        final val = RefreshTokenRequest(
          refreshToken: $checkedConvert('refresh_token', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'refreshToken': 'refresh_token'},
    );

Map<String, dynamic> _$RefreshTokenRequestToJson(
        RefreshTokenRequest instance) =>
    <String, dynamic>{
      'refresh_token': instance.refreshToken,
    };

TokenResponse _$TokenResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'TokenResponse',
      json,
      ($checkedConvert) {
        final val = TokenResponse(
          accessToken: $checkedConvert('access_token', (v) => v as String),
          refreshToken: $checkedConvert('refresh_token', (v) => v as String?),
          expiresAt:
              $checkedConvert('expires_at', (v) => DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'accessToken': 'access_token',
        'refreshToken': 'refresh_token',
        'expiresAt': 'expires_at'
      },
    );

Map<String, dynamic> _$TokenResponseToJson(TokenResponse instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
      'expires_at': instance.expiresAt.toIso8601String(),
    };

LogoutRequest _$LogoutRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'LogoutRequest',
      json,
      ($checkedConvert) {
        final val = LogoutRequest(
          refreshToken: $checkedConvert('refresh_token', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'refreshToken': 'refresh_token'},
    );

Map<String, dynamic> _$LogoutRequestToJson(LogoutRequest instance) =>
    <String, dynamic>{
      'refresh_token': instance.refreshToken,
    };

ChangePasswordRequest _$ChangePasswordRequestFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ChangePasswordRequest',
      json,
      ($checkedConvert) {
        final val = ChangePasswordRequest(
          currentPassword:
              $checkedConvert('current_password', (v) => v as String),
          newPassword: $checkedConvert('new_password', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'currentPassword': 'current_password',
        'newPassword': 'new_password'
      },
    );

Map<String, dynamic> _$ChangePasswordRequestToJson(
        ChangePasswordRequest instance) =>
    <String, dynamic>{
      'current_password': instance.currentPassword,
      'new_password': instance.newPassword,
    };

ForgotPasswordRequest _$ForgotPasswordRequestFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ForgotPasswordRequest',
      json,
      ($checkedConvert) {
        final val = ForgotPasswordRequest(
          email: $checkedConvert('email', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$ForgotPasswordRequestToJson(
        ForgotPasswordRequest instance) =>
    <String, dynamic>{
      'email': instance.email,
    };

ResetPasswordRequest _$ResetPasswordRequestFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'ResetPasswordRequest',
      json,
      ($checkedConvert) {
        final val = ResetPasswordRequest(
          token: $checkedConvert('token', (v) => v as String),
          newPassword: $checkedConvert('new_password', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'newPassword': 'new_password'},
    );

Map<String, dynamic> _$ResetPasswordRequestToJson(
        ResetPasswordRequest instance) =>
    <String, dynamic>{
      'token': instance.token,
      'new_password': instance.newPassword,
    };
