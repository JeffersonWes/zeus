import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../workflow/presentation/providers/workflow_providers.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/schedule_card.dart';
import '../widgets/quick_action_button.dart';
import '../widgets/notification_badge.dart';

class TeacherDashboard extends ConsumerStatefulWidget {
  const TeacherDashboard({super.key});

  @override
  ConsumerState<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends ConsumerState<TeacherDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good ${_getGreeting()}!',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              user?.name ?? 'Teacher',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          NotificationBadge(
            count: 5, // Mock notification count
            onTap: () {
              // TODO: Navigate to notifications
            },
          ),
          IconButton(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                user?.name?.isNotEmpty == true 
                    ? user!.name.substring(0, 1).toUpperCase() 
                    : 'T',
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
      ),
      body: _selectedIndex == 0 ? _buildDashboard() : _buildOtherPages(),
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
            icon: Icon(Icons.class_),
            label: 'Classes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Substitutions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_turned_in),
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
                    'Welcome back, ${user?.name?.split(' ').first ?? 'Teacher'}!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${user?.profile?.departmentName ?? 'Department'} • ${user?.profile?.designation ?? 'Teacher'}',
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
                    icon: Icons.add_circle_outline,
                    label: 'Create Substitution',
                    color: Colors.blue,
                    onTap: () => context.go('/create-substitution'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.assignment_turned_in,
                    label: 'Approve Requests',
                    color: Colors.green,
                    onTap: () => context.go('/teacher-dashboard/requests'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionButton(
                    icon: Icons.upload_file,
                    label: 'Share Files',
                    color: Colors.orange,
                    onTap: () => context.go('/upload-file'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Today's Classes
            Text(
              'Today\'s Classes',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTodayClasses(),

            const SizedBox(height: 24),

            // My Substitutions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Substitutions',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/teacher-dashboard/substitutions'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMySubstitutions(),

            const SizedBox(height: 24),

            // Pending Requests
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pending Approvals',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/teacher-dashboard/requests'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildPendingRequests(),

            const SizedBox(height: 24),

            // Class Statistics
            Text(
              'Class Overview',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildClassStatistics(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayClasses() {
    final user = ref.watch(currentUserProvider);
    final teacherId = user?.id;
    
    if (teacherId == null) {
      return DashboardCard(
        child: Center(
          child: Text('Teacher information not available'),
        ),
      );
    }

    final todayScheduleAsync = ref.watch(todayScheduleProvider(
      TodayScheduleFilters(teacherId: teacherId),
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
            teacher: schedule.sectionName,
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
              Text('Failed to load classes'),
              TextButton(
                onPressed: () => ref.refresh(todayScheduleProvider(
                  TodayScheduleFilters(teacherId: teacherId),
                )),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMySubstitutions() {
    final mySubstitutionsAsync = ref.watch(mySubstitutionsProvider(
      const MySubstitutionFilters(),
    ));

    return mySubstitutionsAsync.when(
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
                  Text('No substitutions'),
                ],
              ),
            ),
          );
        }

        // Show only the latest 3 substitutions
        final recentSubstitutions = substitutions.take(3).toList();

        return Column(
          children: recentSubstitutions.map((sub) => DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.swap_horiz, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      '${_formatDate(sub.date)} - Period ${sub.period}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getSubstitutionStatusColor(sub.status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        sub.status.toUpperCase(),
                        style: TextStyle(
                          color: _getSubstitutionStatusColor(sub.status),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${sub.subjectName} - ${sub.sectionName}'),
                const SizedBox(height: 4),
                Text('Substitute: ${sub.substituteTeacherName}'),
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
                onPressed: () => ref.refresh(mySubstitutionsProvider(
                  const MySubstitutionFilters(),
                )),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPendingRequests() {
    final pendingRequestsAsync = ref.watch(pendingApprovalRequestsProvider(null));

    return pendingRequestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return DashboardCard(
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.assignment_turned_in,
                    size: 48,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 8),
                  Text('No pending requests'),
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
                        request.studentName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${request.title} • ${request.sectionName}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.check, color: Colors.green),
                      onPressed: () {
                        // TODO: Approve request
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: () {
                        // TODO: Reject request
                      },
                    ),
                  ],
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
                onPressed: () => ref.refresh(pendingApprovalRequestsProvider(null)),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassStatistics() {
    return Row(
      children: [
        Expanded(
          child: DashboardCard(
            child: Column(
              children: [
                Icon(
                  Icons.class_,
                  size: 32,
                  color: Colors.blue,
                ),
                const SizedBox(height: 8),
                Text(
                  '8',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  'Classes Today',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DashboardCard(
            child: Column(
              children: [
                Icon(
                  Icons.people,
                  size: 32,
                  color: Colors.green,
                ),
                const SizedBox(height: 8),
                Text(
                  '240',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  'Total Students',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DashboardCard(
            child: Column(
              children: [
                Icon(
                  Icons.assignment,
                  size: 32,
                  color: Colors.orange,
                ),
                const SizedBox(height: 8),
                Text(
                  '12',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                Text(
                  'Pending Requests',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtherPages() {
    return Center(
      child: Text(
        'Page ${_selectedIndex + 1} - Coming Soon',
        style: Theme.of(context).textTheme.headlineMedium,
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

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]}';
  }

  Color _getSubstitutionStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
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
}
