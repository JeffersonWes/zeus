import 'dart:convert';
import 'package:flutter/services.dart';

class AppConfig {
  static AppConfig? _instance;
  static AppConfig get instance => _instance!;

  final String baseUrl;
  final String wsUrl;
  final String environment;

  AppConfig._({
    required this.baseUrl,
    required this.wsUrl,
    required this.environment,
  });

  static Future<void> initialize({String environment = 'development'}) async {
    final configString = await rootBundle.loadString('assets/config/app_config.json');
    final configJson = json.decode(configString) as Map<String, dynamic>;
    
    final envConfig = configJson[environment] as Map<String, dynamic>;
    
    _instance = AppConfig._(
      baseUrl: envConfig['baseUrl'] as String,
      wsUrl: envConfig['wsUrl'] as String,
      environment: envConfig['environment'] as String,
    );
  }

  // Convenience getters for API endpoints
  String get apiVersion => '/api/v1';
  
  // Authentication Endpoints
  String get loginUrl => '$baseUrl$apiVersion/auth/login';
  String get registerUrl => '$baseUrl$apiVersion/auth/register';
  String get refreshUrl => '$baseUrl$apiVersion/auth/refresh';
  String get meUrl => '$baseUrl$apiVersion/auth/me';
  String get logoutUrl => '$baseUrl$apiVersion/auth/logout';
  String get forgotPasswordUrl => '$baseUrl$apiVersion/auth/forgot-password';
  String get resetPasswordUrl => '$baseUrl$apiVersion/auth/reset-password';

  // User Management
  String get usersUrl => '$baseUrl$apiVersion/users';
  String get profileUrl => '$baseUrl$apiVersion/users/profile';

  // Academic Management
  String get departmentsUrl => '$baseUrl$apiVersion/departments';
  String get sectionsUrl => '$baseUrl$apiVersion/sections';
  String get subjectsUrl => '$baseUrl$apiVersion/subjects';

  // Public Endpoints
  String get publicDepartmentsUrl => '$baseUrl$apiVersion/public/departments';
  String get publicSectionsUrl => '$baseUrl$apiVersion/public/sections';

  // Schedule & Timetable
  String get timetableUrl => '$baseUrl$apiVersion/timetable';
  String get scheduleUrl => '$baseUrl$apiVersion/schedule';

  // Workflow Management
  String get substitutionsUrl => '$baseUrl$apiVersion/substitutions';
  String get onDutyRequestsUrl => '$baseUrl$apiVersion/on-duty';
  String get leaveRequestsUrl => '$baseUrl$apiVersion/leave-requests';
  String get requestsUrl => '$baseUrl$apiVersion/requests';

  // File Management
  String get filesUrl => '$baseUrl$apiVersion/files';
  String get uploadUrlEndpoint => '$baseUrl$apiVersion/files/upload-url';
  String get downloadUrlEndpoint => '$baseUrl$apiVersion/files/download';

  // Notifications
  String get notificationsUrl => '$baseUrl$apiVersion/notifications';

  // WebSocket
  String get webSocketUrl => wsUrl;

  // Development helpers
  bool get isDevelopment => environment == 'development';
  bool get isProduction => environment == 'production';
  bool get isStaging => environment == 'staging';
}
