import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/workflow_providers.dart';

class SubstitutionDetailScreen extends ConsumerWidget {
  final String substitutionId;

  const SubstitutionDetailScreen({super.key, required this.substitutionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final substitutionAsync = ref.watch(substitutionByIdProvider(substitutionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Substitution Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(substitutionByIdProvider(substitutionId)),
          ),
        ],
      ),
      body: substitutionAsync.when(
        data: (substitution) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getStatusColor(substitution.status).withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: _getStatusColor(substitution.status),
                      width: 3,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _getStatusIcon(substitution.status),
                      size: 48,
                      color: _getStatusColor(substitution.status),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      substitution.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(substitution.status),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Class Information
                    _buildInfoSection(
                      context,
                      'Class Information',
                      [
                        _buildInfoRow(Icons.book, 'Subject', substitution.subjectName),
                        _buildInfoRow(Icons.class_, 'Section', substitution.sectionName),
                        _buildInfoRow(
                          Icons.calendar_today,
                          'Date',
                          DateFormat('EEEE, MMM dd, yyyy').format(substitution.date),
                        ),
                        _buildInfoRow(Icons.access_time, 'Period', 'Period ${substitution.period}'),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Teacher Information
                    _buildInfoSection(
                      context,
                      'Teacher Information',
                      [
                        _buildInfoRow(
                          Icons.person,
                          'Original Teacher',
                          substitution.originalTeacherName,
                        ),
                        _buildInfoRow(
                          Icons.person_outline,
                          'Substitute Teacher',
                          substitution.substituteTeacherName,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Reason
                    _buildInfoSection(
                      context,
                      'Reason',
                      [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            substitution.reason,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Timestamps
                    _buildInfoSection(
                      context,
                      'Timeline',
                      [
                        _buildInfoRow(
                          Icons.send,
                          'Requested',
                          DateFormat('MMM dd, yyyy hh:mm a').format(substitution.createdAt),
                        ),
                        _buildInfoRow(
                          Icons.update,
                          'Last Updated',
                          DateFormat('MMM dd, yyyy hh:mm a').format(substitution.updatedAt ?? substitution.createdAt),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(substitutionByIdProvider(substitutionId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'rejected':
        return Icons.cancel;
      case 'completed':
        return Icons.done_all;
      default:
        return Icons.help_outline;
    }
  }
}
