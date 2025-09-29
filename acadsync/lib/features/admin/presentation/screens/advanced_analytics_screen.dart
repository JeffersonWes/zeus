import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../widgets/analytics_chart_card.dart';
import '../widgets/stat_card.dart';

class AdvancedAnalyticsScreen extends ConsumerStatefulWidget {
  const AdvancedAnalyticsScreen({super.key});

  @override
  ConsumerState<AdvancedAnalyticsScreen> createState() => _AdvancedAnalyticsScreenState();
}

class _AdvancedAnalyticsScreenState extends ConsumerState<AdvancedAnalyticsScreen> {
  String _selectedPeriod = 'week';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Analytics'),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'day', child: Text('Today')),
              const PopupMenuItem(value: 'week', child: Text('This Week')),
              const PopupMenuItem(value: 'month', child: Text('This Month')),
              const PopupMenuItem(value: 'year', child: Text('This Year')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // TODO: Refresh analytics data
        },
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          children: [
            // Overview Stats
            Text(
              'Overview',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Users',
                    value: '1,234',
                    icon: Icons.people,
                    color: Colors.blue,
                    trend: '+12%',
                    trendUp: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Active Today',
                    value: '856',
                    icon: Icons.trending_up,
                    color: Colors.green,
                    trend: '+5%',
                    trendUp: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Requests',
                    value: '342',
                    icon: Icons.assignment,
                    color: Colors.orange,
                    trend: '-3%',
                    trendUp: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Files Shared',
                    value: '89',
                    icon: Icons.insert_drive_file,
                    color: Colors.purple,
                    trend: '+18%',
                    trendUp: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // User Activity Chart
            Text(
              'User Activity',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AnalyticsChartCard(
              title: 'Daily Active Users',
              chartType: ChartType.line,
              data: _getMockLineData(),
            ),
            const SizedBox(height: 24),

            // Request Distribution
            Text(
              'Request Distribution',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AnalyticsChartCard(
              title: 'Requests by Type',
              chartType: ChartType.pie,
              data: _getMockPieData(),
            ),
            const SizedBox(height: 24),

            // Department Activity
            Text(
              'Department Activity',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AnalyticsChartCard(
              title: 'Activity by Department',
              chartType: ChartType.bar,
              data: _getMockBarData(),
            ),
            const SizedBox(height: 24),

            // Substitution Trends
            Text(
              'Substitution Trends',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AnalyticsChartCard(
              title: 'Weekly Substitutions',
              chartType: ChartType.line,
              data: _getMockSubstitutionData(),
            ),
            const SizedBox(height: 24),

            // File Upload Trends
            Text(
              'File Upload Trends',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AnalyticsChartCard(
              title: 'Files Uploaded',
              chartType: ChartType.bar,
              data: _getMockFileData(),
            ),
          ],
        ),
      ),
    );
  }

  List<ChartDataPoint> _getMockLineData() {
    return [
      ChartDataPoint(label: 'Mon', value: 120),
      ChartDataPoint(label: 'Tue', value: 150),
      ChartDataPoint(label: 'Wed', value: 180),
      ChartDataPoint(label: 'Thu', value: 160),
      ChartDataPoint(label: 'Fri', value: 200),
      ChartDataPoint(label: 'Sat', value: 90),
      ChartDataPoint(label: 'Sun', value: 70),
    ];
  }

  List<ChartDataPoint> _getMockPieData() {
    return [
      ChartDataPoint(label: 'Leave', value: 45, color: Colors.blue),
      ChartDataPoint(label: 'On-Duty', value: 30, color: Colors.green),
      ChartDataPoint(label: 'Substitution', value: 25, color: Colors.orange),
    ];
  }

  List<ChartDataPoint> _getMockBarData() {
    return [
      ChartDataPoint(label: 'CSE', value: 85),
      ChartDataPoint(label: 'ECE', value: 72),
      ChartDataPoint(label: 'EEE', value: 68),
      ChartDataPoint(label: 'MECH', value: 54),
      ChartDataPoint(label: 'CIVIL', value: 48),
    ];
  }

  List<ChartDataPoint> _getMockSubstitutionData() {
    return [
      ChartDataPoint(label: 'Week 1', value: 12),
      ChartDataPoint(label: 'Week 2', value: 18),
      ChartDataPoint(label: 'Week 3', value: 15),
      ChartDataPoint(label: 'Week 4', value: 22),
    ];
  }

  List<ChartDataPoint> _getMockFileData() {
    return [
      ChartDataPoint(label: 'Notes', value: 45),
      ChartDataPoint(label: 'Assignments', value: 32),
      ChartDataPoint(label: 'Materials', value: 28),
      ChartDataPoint(label: 'Other', value: 15),
    ];
  }
}
