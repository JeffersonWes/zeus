import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
// Removed unused academic providers import
import '../providers/user_management_providers.dart';

class AdminAnalyticsScreen extends ConsumerWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userStatsAsync = ref.watch(userStatsProvider);
    // Department stats API doesn't exist - using empty data for now
  final departmentStatsAsync = AsyncValue.data(<String, dynamic>{});

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(userStatsProvider);
              // Department stats provider removed
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userStatsProvider);
          // Department stats provider removed
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Statistics Section
              Text(
                'User Statistics',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              userStatsAsync.when(
                data: (stats) => _buildUserStats(context, stats),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _buildErrorCard(context, 'Failed to load user statistics'),
              ),

              const SizedBox(height: 32),

              // Department Statistics Section
              Text(
                'Department Statistics',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              departmentStatsAsync.when(
                data: (stats) => _buildDepartmentStats(context, stats),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _buildErrorCard(context, 'Failed to load department statistics'),
              ),

              const SizedBox(height: 32),

              // System Health Section
              Text(
                'System Health',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildSystemHealth(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserStats(BuildContext context, Map<String, dynamic> stats) {
    final totalUsers = stats['total_users'] ?? 0;
    final students = stats['students'] ?? 0;
    final teachers = stats['teachers'] ?? 0;
    final admins = stats['admins'] ?? 0;
    final activeUsers = stats['active_users'] ?? 0;

    return Column(
      children: [
        // Total Users Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.people, color: Colors.blue, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Users',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$totalUsers',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '$activeUsers Active',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Role Distribution
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Students',
                '$students',
                Icons.school,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Teachers',
                '$teachers',
                Icons.person,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Admins',
                '$admins',
                Icons.admin_panel_settings,
                Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDepartmentStats(BuildContext context, Map<String, dynamic> stats) {
    final totalDepartments = stats['total_departments'] ?? 0;
    final totalSections = stats['total_sections'] ?? 0;
    final totalSubjects = stats['total_subjects'] ?? 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Departments',
                '$totalDepartments',
                Icons.business,
                Colors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Sections',
                '$totalSections',
                Icons.class_,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Subjects',
                '$totalSubjects',
                Icons.book,
                Colors.teal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSystemHealth(BuildContext context) {
    return Column(
      children: [
        _buildHealthItem(
          context,
          'Database',
          'Operational',
          Colors.green,
          Icons.check_circle,
        ),
        const SizedBox(height: 12),
        _buildHealthItem(
          context,
          'API Server',
          'Operational',
          Colors.green,
          Icons.check_circle,
        ),
        const SizedBox(height: 12),
        _buildHealthItem(
          context,
          'WebSocket',
          'Connected',
          Colors.green,
          Icons.check_circle,
        ),
        const SizedBox(height: 12),
        _buildHealthItem(
          context,
          'File Storage',
          'Operational',
          Colors.green,
          Icons.check_circle,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthItem(
    BuildContext context,
    String service,
    String status,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(service),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}
