import '../config/app_config.dart';

class ApiConstants {
  // Dynamic base URLs from config
  static String get baseUrl => AppConfig.instance.baseUrl;
  static String get wsUrl => AppConfig.instance.wsUrl;
  
  // API Version
  static const String apiVersion = '/api/v1';
  
  // Authentication Endpoints
  static const String login = '$apiVersion/auth/login';
  static const String register = '$apiVersion/auth/register';
  static const String refresh = '$apiVersion/auth/refresh';
  static const String me = '$apiVersion/auth/me';
  static const String logout = '$apiVersion/auth/logout';
  static const String forgotPassword = '$apiVersion/auth/forgot-password';
  static const String resetPassword = '$apiVersion/auth/reset-password';
  static const String changePassword = '$apiVersion/auth/change-password';
  static const String authForgotPassword = '$apiVersion/auth/forgot-password';
  static const String authResetPassword = '$apiVersion/auth/reset-password';
  
  // User Management
  static const String users = '$apiVersion/users';
  static const String profile = '$apiVersion/users/profile';
  
  // Academic Management
  static const String departments = '$apiVersion/departments';
  static const String sections = '$apiVersion/sections';
  static const String subjects = '$apiVersion/subjects';
  
  // Public Endpoints (No Authentication Required)
  static const String publicDepartments = '$apiVersion/public/departments';
  static const String publicSections = '$apiVersion/public/sections';
  static const String timetable = '$apiVersion/timetable';
  static const String schedule = '$apiVersion/schedule';
  
  // Workflow Management
  static const String substitutions = '$apiVersion/substitutions';
  static const String onDutyRequests = '$apiVersion/on-duty';
  static const String leaveRequests = '$apiVersion/leave-requests';
  
  // File Management
  static const String files = '$apiVersion/files';
  static const String uploadUrl = '$apiVersion/files/upload-url';
  static const String downloadUrl = '$apiVersion/files/download';
  
  // Notifications
  static const String notifications = '$apiVersion/notifications';
  
  // WebSocket Events
  static const String wsSubstitutionUpdate = 'substitution_update';
  static const String wsRequestUpdate = 'request_update';
  static const String wsScheduleUpdate = 'schedule_update';
  static const String wsNotification = 'notification';
  
  // Headers
  static const String authHeader = 'Authorization';
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
  
  // Token Configuration
  static const int accessTokenExpiryMinutes = 15;
  static const int refreshTokenExpiryDays = 7;
  
  // Request Limits
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const int maxDailyOnDutyRequests = 3;
  static const int requestTimeoutSeconds = 30;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}
