import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/request_model.dart';
import '../providers/workflow_providers.dart';
import '../widgets/request_timeline.dart';
import '../widgets/approval_dialog.dart';

class RequestDetailScreen extends ConsumerWidget {
  final String requestId;

  const RequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final requestAsync = ref.watch(requestByIdProvider(requestId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(requestByIdProvider(requestId)),
          ),
        ],
      ),
      body: requestAsync.when(
        data: (request) => _buildRequestDetails(context, ref, request),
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
                onPressed: () => ref.invalidate(requestByIdProvider(requestId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestDetails(BuildContext context, WidgetRef ref, Request request) {
    final theme = Theme.of(context);
    final canApprove = _canApproveRequest(request);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _getStatusColor(request.status).withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: _getStatusColor(request.status),
                  width: 3,
                ),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _getStatusIcon(request.status),
                  size: 48,
                  color: _getStatusColor(request.status),
                ),
                const SizedBox(height: 8),
                Text(
                  request.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(request.status),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  request.type.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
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
                // Title
                Text(
                  request.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // Request Information
                _buildInfoSection(
                  context,
                  'Request Information',
                  [
                    _buildInfoRow(Icons.person, 'Student', request.studentName),
                    _buildInfoRow(Icons.class_, 'Section', request.sectionName),
                    _buildInfoRow(
                      Icons.calendar_today,
                      'Duration',
                      '${DateFormat('MMM dd, yyyy').format(request.fromDate)} - ${DateFormat('MMM dd, yyyy').format(request.toDate)}',
                    ),
                    _buildInfoRow(
                      Icons.access_time,
                      'Submitted',
                      DateFormat('MMM dd, yyyy hh:mm a').format(request.createdAt),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Description
                _buildInfoSection(
                  context,
                  'Description',
                  [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        request.description ?? 'No description provided',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Documents (if any) - TODO: Add when Request model has documentUrl
                // const SizedBox(height: 24),

                // Timeline
                _buildInfoSection(
                  context,
                  'Request Timeline',
                  [
                    RequestTimeline(request: request),
                  ],
                ),
                const SizedBox(height: 24),

                // Approval/Rejection Section
                if (canApprove && request.status == 'pending') ...[
                  _buildInfoSection(
                    context,
                    'Action Required',
                    [
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showApprovalDialog(
                                context,
                                ref,
                                request,
                                false,
                              ),
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text(
                                'Reject',
                                style: TextStyle(color: Colors.red),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showApprovalDialog(
                                context,
                                ref,
                                request,
                                true,
                              ),
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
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
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.help_outline;
    }
  }

  bool _canApproveRequest(Request request) {
    // TODO: Check if current user has permission to approve
    // This would check if user is tutor/HoD based on request type
    return request.status == 'pending';
  }

  void _showApprovalDialog(
    BuildContext context,
    WidgetRef ref,
    Request request,
    bool isApproval,
  ) {
    showDialog(
      context: context,
      builder: (context) => ApprovalDialog(
        request: request,
        isApproval: isApproval,
        onSubmit: (comments) {
          if (isApproval) {
            ref.read(requestNotifierProvider.notifier).approveRequest(
                  requestId: request.id,
                  comments: comments,
                );
          } else {
            ref.read(requestNotifierProvider.notifier).rejectRequest(
                  requestId: request.id,
                  reason: comments,
                );
          }
          Navigator.pop(context);
          Navigator.pop(context); // Go back to previous screen
        },
      ),
    );
  }
}
