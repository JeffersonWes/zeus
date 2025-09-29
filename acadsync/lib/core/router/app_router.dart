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
import '../../features/dashboard/presentation/screens/teacher_dashboard.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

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
        builder: (context, state) => const ForgotPasswordScreen(),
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
        builder: (context, state) => const AdminDashboard(),
        routes: [
          GoRoute(
            path: 'users',
            name: 'admin-users',
            builder: (context, state) => const AdminUsersScreen(),
          ),
          GoRoute(
            path: 'departments',
            name: 'admin-departments',
            builder: (context, state) => const AdminDepartmentsScreen(),
          ),
          GoRoute(
            path: 'timetable',
            name: 'admin-timetable',
            builder: (context, state) => const AdminTimetableScreen(),
          ),
          GoRoute(
            path: 'analytics',
            name: 'admin-analytics',
            builder: (context, state) => const AdminAnalyticsScreen(),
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
          final id = state.pathParameters['id']!;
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

// Placeholder screens (to be implemented)
class StudentScheduleScreen extends StatelessWidget {
  const StudentScheduleScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Student Schedule')));
}

class StudentSubstitutionsScreen extends StatelessWidget {
  const StudentSubstitutionsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Student Substitutions')));
}

class StudentRequestsScreen extends StatelessWidget {
  const StudentRequestsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Student Requests')));
}

class StudentFilesScreen extends StatelessWidget {
  const StudentFilesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Student Files')));
}

class TeacherClassesScreen extends StatelessWidget {
  const TeacherClassesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Teacher Classes')));
}

class TeacherSubstitutionsScreen extends StatelessWidget {
  const TeacherSubstitutionsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Teacher Substitutions')));
}

class TeacherRequestsScreen extends StatelessWidget {
  const TeacherRequestsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Teacher Requests')));
}

class TeacherFilesScreen extends StatelessWidget {
  const TeacherFilesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Teacher Files')));
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Admin Users')));
}

class AdminDepartmentsScreen extends StatelessWidget {
  const AdminDepartmentsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Admin Departments')));
}

class AdminTimetableScreen extends StatelessWidget {
  const AdminTimetableScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Admin Timetable')));
}

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Admin Analytics')));
}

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

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Notification Settings')));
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

class CreateSubstitutionScreen extends StatelessWidget {
  const CreateSubstitutionScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Create Substitution')));
}

class CreateRequestScreen extends StatelessWidget {
  final String requestType;
  const CreateRequestScreen({super.key, required this.requestType});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Create $requestType Request')));
}

class UploadFileScreen extends StatelessWidget {
  const UploadFileScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Upload File')));
}

class ErrorScreen extends StatelessWidget {
  final String error;
  const ErrorScreen({super.key, required this.error});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
