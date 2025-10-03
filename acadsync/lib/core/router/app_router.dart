import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/dashboard/presentation/screens/student_dashboard.dart';
import '../../features/dashboard/presentation/screens/student_schedule_screen.dart';
import '../../features/dashboard/presentation/screens/student_substitutions_screen.dart';
import '../../features/dashboard/presentation/screens/student_requests_screen.dart';
import '../../features/dashboard/presentation/screens/student_files_screen.dart';
import '../../features/dashboard/presentation/screens/teacher_dashboard.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard_complete.dart';
import '../../features/admin/presentation/screens/admin_users_screen.dart';
import '../../features/admin/presentation/screens/admin_academics_screen.dart';
import '../../features/admin/presentation/screens/admin_departments_screen.dart';
import '../../features/admin/presentation/screens/admin_periods_screen.dart';
import '../../features/admin/presentation/screens/admin_timetable_screen.dart';
import '../../features/admin/presentation/screens/admin_timetable_editor_screen.dart';
import '../../features/admin/presentation/screens/admin_analytics_screen.dart';
import '../../features/admin/presentation/screens/admin_subjects_screen.dart';
import '../../features/admin/presentation/screens/admin_sections_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/notifications/presentation/screens/notification_settings_screen.dart';
import '../../features/workflow/presentation/screens/create_request_screen.dart'
    show CreateRequestScreen;
import '../../features/workflow/presentation/screens/create_substitution_screen.dart';
import '../../features/workflow/presentation/screens/teacher_requests_management_screen.dart';
import '../../features/teacher/presentation/screens/teacher_classes_screen.dart';
import '../../features/teacher/presentation/screens/teacher_substitutions_screen.dart';
import '../../features/teacher/presentation/screens/teacher_files_screen.dart';
import '../../features/files/presentation/screens/upload_file_screen.dart';
import '../../features/common/presentation/screens/error_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isLoading = authState.isLoading;
      final currentPath = state.uri.path;

      // Show splash screen while loading
      if (isLoading && currentPath != '/splash') {
        return '/splash';
      }

      // Redirect to appropriate dashboard if authenticated
      if (isAuthenticated && _isAuthRoute(currentPath)) {
        final userRole = authState.user?.role;
        switch (userRole) {
          case AppConstants.roleStudent:
            return '/student-dashboard';
          case AppConstants.roleTeacher:
            return '/teacher-dashboard';
          case AppConstants.roleAdmin:
            return '/admin-dashboard';
          default:
            return '/login';
        }
      }

      // Redirect to login if not authenticated and trying to access protected routes
      if (!isAuthenticated && _isProtectedRoute(currentPath)) {
        return '/login';
      }

      return null; // No redirect needed
    },
    routes: [
      // Splash Route
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) {
          String? prefillEmail;
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            final candidate = extra['prefillEmail'];
            if (candidate is String && candidate.trim().isNotEmpty) {
              prefillEmail = candidate.trim();
            }
          } else if (extra is String && extra.trim().isNotEmpty) {
            prefillEmail = extra.trim();
          }

          return ForgotPasswordScreen(prefillEmail: prefillEmail);
        },
      ),

      // Dashboard Routes
      GoRoute(
        path: '/student-dashboard',
        name: 'student-dashboard',
        builder: (context, state) => const StudentDashboard(),
        routes: [
          GoRoute(
            path: 'schedule',
            name: 'student-schedule',
            builder: (context, state) => const StudentScheduleScreen(),
          ),
          GoRoute(
            path: 'substitutions',
            name: 'student-substitutions',
            builder: (context, state) => const StudentSubstitutionsScreen(),
          ),
          GoRoute(
            path: 'requests',
            name: 'student-requests',
            builder: (context, state) => const StudentRequestsScreen(),
          ),
          GoRoute(
            path: 'files',
            name: 'student-files',
            builder: (context, state) => const StudentFilesScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/teacher-dashboard',
        name: 'teacher-dashboard',
        builder: (context, state) => const TeacherDashboard(),
        routes: [
          GoRoute(
            path: 'classes',
            name: 'teacher-classes',
            builder: (context, state) => const TeacherClassesScreen(),
          ),
          GoRoute(
            path: 'substitutions',
            name: 'teacher-substitutions',
            builder: (context, state) => const TeacherSubstitutionsScreen(),
          ),
          GoRoute(
            path: 'requests',
            name: 'teacher-requests',
            builder: (context, state) => const TeacherRequestsScreen(),
          ),
          GoRoute(
            path: 'files',
            name: 'teacher-files',
            builder: (context, state) => const TeacherFilesScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/admin-dashboard',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardComplete(),
        routes: [
          GoRoute(
            path: 'users',
            name: 'admin-users',
            builder: (context, state) => const AdminUsersScreen(),
          ),
          GoRoute(
            path: 'academics',
            name: 'admin-academics',
            builder: (context, state) {
              final tabParam = state.uri.queryParameters['tab'];
              final initialTab = int.tryParse(tabParam ?? '') ?? 0;
              return Scaffold(
                appBar: AppBar(
                  title: const Text('Academics Hub'),
                ),
                body: AdminAcademicsScreen(initialTab: initialTab),
              );
            },
            routes: [
              GoRoute(
                path: 'sections',
                name: 'admin-academics-sections',
                builder: (context, state) => const AdminSectionsScreen(),
              ),
              GoRoute(
                path: 'periods',
                name: 'admin-academics-periods',
                builder: (context, state) => const AdminPeriodsScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'departments',
            name: 'admin-departments',
            builder: (context, state) => const AdminDepartmentsScreen(),
          ),
          GoRoute(
            path: 'sections',
            name: 'admin-sections',
            builder: (context, state) => const AdminSectionsScreen(),
          ),
          GoRoute(
            path: 'periods',
            name: 'admin-periods',
            builder: (context, state) => const AdminPeriodsScreen(),
          ),
          GoRoute(
            path: 'timetable',
            name: 'admin-timetable',
            builder: (context, state) => const AdminTimetableScreen(),
            routes: [
              GoRoute(
                path: 'editor',
                name: 'admin-timetable-editor',
                builder: (context, state) {
                  final extra = state.extra as Map<String, dynamic>?;
                  return AdminTimetableEditorScreen(
                    sectionId: extra?['sectionId'] as String?,
                    sectionName: extra?['sectionName'] as String?,
                    departmentId: extra?['departmentId'] as String?,
                    year: extra?['year'] as int?,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: 'analytics',
            name: 'admin-analytics',
            builder: (context, state) => const AdminAnalyticsScreen(),
          ),
          GoRoute(
            path: 'subjects',
            name: 'admin-subjects',
            builder: (context, state) => const AdminSubjectsScreen(),
          ),
        ],
      ),

      // Profile Routes
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            name: 'edit-profile',
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: 'change-password',
            name: 'change-password',
            builder: (context, state) => const ChangePasswordScreen(),
          ),
        ],
      ),

      // Notifications Route
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Settings Routes
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'notifications',
            name: 'notification-settings',
            builder: (context, state) => const NotificationSettingsScreen(),
          ),
          GoRoute(
            path: 'security',
            name: 'security-settings',
            builder: (context, state) => const SecuritySettingsScreen(),
          ),
          GoRoute(
            path: 'about',
            name: 'about',
            builder: (context, state) => const AboutScreen(),
          ),
        ],
      ),

      // Detailed View Routes
      GoRoute(
        path: '/substitution/:id',
        name: 'substitution-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SubstitutionDetailScreen(substitutionId: id);
        },
      ),

      GoRoute(
        path: '/request/:id',
        name: 'request-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return RequestDetailScreen(requestId: id);
        },
      ),

      GoRoute(
        path: '/file/:id',
        name: 'file-detail',
        builder: (context, state) {
          final id = Uri.decodeComponent(state.pathParameters['id']!);
          return FileDetailScreen(fileId: id);
        },
      ),

      // Create/Edit Routes
      GoRoute(
        path: '/create-substitution',
        name: 'create-substitution',
        builder: (context, state) => const CreateSubstitutionScreen(),
      ),

      GoRoute(
        path: '/create-request',
        name: 'create-request',
        builder: (context, state) {
          final type = state.uri.queryParameters['type'] ?? 'leave';
          return CreateRequestScreen(requestType: type);
        },
      ),

      GoRoute(
        path: '/upload-file',
        name: 'upload-file',
        builder: (context, state) => const UploadFileScreen(),
      ),

      // Error Route
      GoRoute(
        path: '/error',
        name: 'error',
        builder: (context, state) {
          final error = state.extra as String? ?? 'An unknown error occurred';
          return ErrorScreen(error: error);
        },
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(
      error: 'Page not found: ${state.uri.path}',
    ),
  );
});

// Helper functions
bool _isAuthRoute(String path) {
  return ['/login', '/register', '/splash'].contains(path);
}

bool _isProtectedRoute(String path) {
  return !['/login', '/register', '/splash', '/error'].contains(path) &&
         !path.startsWith('/error');
}

// Navigation Extensions
extension GoRouterExtension on GoRouter {
  void goToRoleDashboard(String role) {
    switch (role) {
      case AppConstants.roleStudent:
        go('/student-dashboard');
        break;
      case AppConstants.roleTeacher:
        go('/teacher-dashboard');
        break;
      case AppConstants.roleAdmin:
        go('/admin-dashboard');
        break;
      default:
        go('/login');
    }
  }
}


// TeacherClassesScreen, TeacherSubstitutionsScreen, TeacherFilesScreen are now imported from features/teacher/presentation/screens/

class TeacherRequestsScreen extends StatelessWidget {
  const TeacherRequestsScreen({super.key});
  @override
  Widget build(BuildContext context) => const TeacherRequestsManagementScreen();
}

// Admin screens are now imported from features/admin/presentation/screens/

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Edit Profile')));
}

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Change Password')));
}

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Security Settings')));
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('About')));
}

class SubstitutionDetailScreen extends StatelessWidget {
  final String substitutionId;
  const SubstitutionDetailScreen({super.key, required this.substitutionId});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Substitution Detail: $substitutionId')));
}

class RequestDetailScreen extends StatelessWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Request Detail: $requestId')));
}

class FileDetailScreen extends StatelessWidget {
  final String fileId;
  const FileDetailScreen({super.key, required this.fileId});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('File Detail: $fileId')));
}

// CreateSubstitutionScreen and CreateRequestScreen are now imported from features/workflow/presentation/screens/
// UploadFileScreen and ErrorScreen are now imported from their respective feature modules
