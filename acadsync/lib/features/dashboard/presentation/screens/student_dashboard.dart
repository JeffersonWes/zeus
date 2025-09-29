import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/websocket_status_indicator.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../workflow/presentation/providers/workflow_providers.dart';
import '../../data/providers/student_dashboard_providers.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/schedule_card.dart';
import '../widgets/quick_action_button.dart';
import '../widgets/notification_badge.dart';
import 'student_files_screen.dart';
import 'student_requests_screen.dart';
import 'student_schedule_screen.dart';
import 'student_substitutions_screen.dart';

class StudentDashboard extends ConsumerStatefulWidget {
  const StudentDashboard({super.key});

  @override
  ConsumerState<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends ConsumerState<StudentDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good ${_getGreeting()}!',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    user?.name ?? 'Student',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              actions: [
                const WebSocketStatusIndicator(showLabel: false),
                const SizedBox(width: 8),
                NotificationBadge(
                  count: 3, // Mock notification count
                  onTap: () {
                    // TODO: Navigate to notifications
                  },
                ),
                IconButton(
                  icon: CircleAvatar(
                    radius: 16,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      user?.name.substring(0, 1).toUpperCase() ?? 'S',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onPressed: () => context.go('/profile'),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(),
          const StudentScheduleScreen(),
          const StudentSubstitutionsScreen(),
          const StudentRequestsScreen(),
          const StudentFilesScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Substitutions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Files',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return RefreshIndicator(
      onRefresh: () async {
        // TODO: Refresh dashboard data
        await Future.delayed(const Duration(seconds: 1));
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, ${user?.name.split(' ').first ?? 'Student'}!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${user?.profile?.sectionName ?? 'Section'} • ${user?.profile?.departmentName ?? 'Department'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.today,
                        color: theme.colorScheme.onPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _getCurrentDate(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.assignment_add,
                    label: 'Leave Request',
                    color: Colors.blue,
                    onTap: () => context.go('/create-request?type=leave'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.work_outline,
                    label: 'On-Duty Request',
                    color: Colors.green,
                    onTap: () => context.go('/create-request?type=onduty'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.upload_file,
                    label: 'Upload File',
                    color: Colors.orange,
                    onTap: () => context.go('/upload-file'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Today's Schedule
            Text(
              'Today\'s Schedule',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTodaySchedule(),

            const SizedBox(height: 24),

            // Active Substitutions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Active Substitutions',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/student-dashboard/substitutions'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildActiveSubstitutions(),

            const SizedBox(height: 24),

            // Request Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Requests',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/student-dashboard/requests'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRequestStatus(),

            const SizedBox(height: 24),

            // Recent Files
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Files',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/student-dashboard/files'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRecentFiles(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySchedule() {
    final user = ref.watch(currentUserProvider);
    final sectionId = user?.profile?.sectionId;
    
    if (sectionId == null) {
      return DashboardCard(
        child: Center(
          child: Text('Section information not available'),
        ),
      );
    }

    final todayScheduleAsync = ref.watch(todayScheduleProvider(
      TodayScheduleFilters(sectionId: sectionId),
    ));

    return todayScheduleAsync.when(
      data: (schedules) {
        if (schedules.isEmpty) {
          return DashboardCard(
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.free_breakfast,
                    size: 48,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 8),
                  Text('No classes today!'),
                ],
              ),
            ),
          );
        }

        return Column(
          children: schedules.map((schedule) => ScheduleCard(
            time: '${schedule.startTime} - ${schedule.endTime}',
            subject: '${schedule.subjectName} (${schedule.subjectCode})',
            teacher: schedule.teacherName,
            room: schedule.room,
          )).toList(),
        );
      },
      loading: () => DashboardCard(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => DashboardCard(
        child: Center(
          child: Column(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(height: 8),
              Text('Failed to load schedule'),
              TextButton(
                onPressed: () => ref.refresh(todayScheduleProvider(
                  TodayScheduleFilters(sectionId: sectionId),
                )),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveSubstitutions() {
    final user = ref.watch(currentUserProvider);
    final sectionId = user?.profile?.sectionId;
    
    if (sectionId == null) {
      return DashboardCard(
        child: Center(
          child: Text('Section information not available'),
        ),
      );
    }

    final todaySubstitutionsAsync = ref.watch(todaySubstitutionsProvider(
      TodaySubstitutionFilters(sectionId: sectionId),
    ));

    return todaySubstitutionsAsync.when(
      data: (substitutions) {
        if (substitutions.isEmpty) {
          return DashboardCard(
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 48,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 8),
                  Text('No substitutions today'),
                ],
              ),
            ),
          );
        }

        return Column(
          children: substitutions.map((sub) => DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.swap_horiz, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      'Period ${sub.period}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: sub.isApproved ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        sub.status.toUpperCase(),
                        style: TextStyle(
                          color: sub.isApproved ? Colors.green : Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${sub.subjectName} (${sub.subjectCode})'),
                const SizedBox(height: 4),
                Text('${sub.originalTeacherName} → ${sub.substituteTeacherName}'),
                const SizedBox(height: 4),
                Text(
                  'Reason: ${sub.reason}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )).toList(),
        );
      },
      loading: () => DashboardCard(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => DashboardCard(
        child: Center(
          child: Column(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(height: 8),
              Text('Failed to load substitutions'),
              TextButton(
                onPressed: () => ref.refresh(todaySubstitutionsProvider(
                  TodaySubstitutionFilters(sectionId: sectionId),
                )),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestStatus() {
    final myRequestsAsync = ref.watch(myRequestsProvider(
      const MyRequestFilters(),
    ));

    return myRequestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return DashboardCard(
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text('No requests yet'),
                ],
              ),
            ),
          );
        }

        // Show only the latest 3 requests
        final recentRequests = requests.take(3).toList();

        return Column(
          children: recentRequests.map((request) => DashboardCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getRequestTypeColor(request.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getRequestTypeIcon(request.type),
                    color: _getRequestTypeColor(request.type),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${_formatDate(request.fromDate)} - ${_formatDate(request.toDate)}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    request.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(request.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          )).toList(),
        );
      },
      loading: () => DashboardCard(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => DashboardCard(
        child: Center(
          child: Column(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(height: 8),
              Text('Failed to load requests'),
              TextButton(
                onPressed: () => ref.refresh(myRequestsProvider(
                  const MyRequestFilters(),
                )),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentFiles() {
    final recentFilesAsync = ref.watch(studentRecentFilesProvider);

    return recentFilesAsync.when(
      data: (files) {
        if (files.isEmpty) {
          return DashboardCard(
            child: Center(
              child: Column(
                children: const [
                  Icon(
                    Icons.folder_open,
                    size: 48,
                    color: Colors.blueGrey,
                  ),
                  SizedBox(height: 8),
                  Text('No files available yet'),
                ],
              ),
            ),
          );
        }

        final recentFiles = files.take(3).toList();

        return Column(
          children: recentFiles.map((file) => DashboardCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getFileIcon(file.name),
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.originalName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${file.type} • ${file.formattedSize}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatDate(file.createdAt),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )).toList(),
        );
      },
      loading: () => DashboardCard(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => DashboardCard(
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(height: 8),
              const Text('Failed to load files'),
              TextButton(
                onPressed: () => ref.refresh(studentRecentFilesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getRequestTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'leave':
        return Colors.blue;
      case 'onduty':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRequestTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'leave':
        return Icons.assignment;
      case 'onduty':
        return Icons.work;
      default:
        return Icons.assignment_outlined;
    }
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]}';
  }
}
