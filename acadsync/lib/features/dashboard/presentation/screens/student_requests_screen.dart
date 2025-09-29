import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/request_model.dart';
import '../../../workflow/presentation/providers/workflow_providers.dart';
import '../widgets/dashboard_card.dart';

class StudentRequestsScreen extends ConsumerStatefulWidget {
  const StudentRequestsScreen({super.key});

  @override
  ConsumerState<StudentRequestsScreen> createState() => _StudentRequestsScreenState();
}

class _StudentRequestsScreenState extends ConsumerState<StudentRequestsScreen> {
  String? _selectedType; // leave, onduty, or null for all
  String? _selectedStatus; // pending, approved, rejected

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filters = MyRequestFilters(
      type: _selectedType,
      status: _selectedStatus,
    );

    final requestsProvider = myRequestsProvider(filters);
    final requestsAsync = ref.watch(requestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(requestsProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.defaultPadding,
              AppConstants.defaultPadding,
              AppConstants.defaultPadding,
              8,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Type',
                          border: OutlineInputBorder(),
                        ),
                        items: const <DropdownMenuItem<String?>>[
                          DropdownMenuItem<String?>(value: null, child: Text('All Types')),
                          DropdownMenuItem<String?>(value: 'leave', child: Text('Leave')),
                          DropdownMenuItem<String?>(value: 'onduty', child: Text('On-duty')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const <DropdownMenuItem<String?>>[
                          DropdownMenuItem<String?>(value: null, child: Text('All Statuses')),
                          DropdownMenuItem<String?>(value: 'pending', child: Text('Pending')),
                          DropdownMenuItem<String?>(value: 'approved', child: Text('Approved')),
                          DropdownMenuItem<String?>(value: 'rejected', child: Text('Rejected')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        _selectedType = null;
                        _selectedStatus = null;
                      }),
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Reset Filters'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => _openCreateRequest(requestsProvider),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('New Request'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: requestsAsync.when(
              data: (requests) {
                if (requests.isEmpty) {
                  return _buildEmptyState(theme);
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(requestsProvider);
                    await ref.read(requestsProvider.future);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];
                      return _buildRequestCard(request);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(error.toString(), requestsProvider),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateRequest(FutureProvider<List<Request>> requestsProvider) async {
    final type = _selectedType ?? 'leave';
    final result = await context.push<bool>('/create-request?type=$type');
    if (result == true) {
      ref.invalidate(requestsProvider);
    }
  }

  Widget _buildRequestCard(Request request) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(request.status);

    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_typeIcon(request.type), color: statusColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  request.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  request.status.toUpperCase(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(request.description, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.date_range, size: 16),
              const SizedBox(width: 4),
              Text(
                '${DateFormat('dd MMM').format(request.fromDate)} - ${DateFormat('dd MMM').format(request.toDate)}'
                ' • ${request.totalDays} day(s)',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16),
              const SizedBox(width: 4),
              Text('Updated ${DateFormat('dd MMM, hh:mm a').format(request.updatedAt ?? request.createdAt)}'),
            ],
          ),
          if (request.attachments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: request.attachments
                  .map((attachment) => Chip(
                        label: Text(attachment.split('/').last),
                        avatar: const Icon(Icons.attachment, size: 16),
                      ))
                  .toList(),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push('/request/${request.id}'),
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        DashboardCard(
          child: Column(
            children: [
              Icon(Icons.assignment_outlined, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              const Text('No requests yet'),
              const SizedBox(height: 8),
              const Text('Create a new leave or on-duty request to see it listed here.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(
    String message,
    FutureProvider<List<Request>> requestsProvider,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              ref.invalidate(requestsProvider);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'onduty':
        return Icons.work_outline;
      case 'leave':
        return Icons.assignment;
      default:
        return Icons.assignment_outlined;
    }
  }
}
