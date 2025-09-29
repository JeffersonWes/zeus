import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/substitution_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../workflow/presentation/providers/workflow_providers.dart';
import '../widgets/dashboard_card.dart';

class StudentSubstitutionsScreen extends ConsumerStatefulWidget {
  const StudentSubstitutionsScreen({super.key});

  @override
  ConsumerState<StudentSubstitutionsScreen> createState() => _StudentSubstitutionsScreenState();
}

class _StudentSubstitutionsScreenState extends ConsumerState<StudentSubstitutionsScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _showTodayOnly = true;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final sectionId = user?.profile?.sectionId;

    if (sectionId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Substitutions')),
        body: const Center(child: Text('Section information not available.')),
      );
    }

    final todayProvider = todaySubstitutionsProvider(
      TodaySubstitutionFilters(sectionId: sectionId),
    );

    final customFilter = SubstitutionFilters(
      sectionId: sectionId,
      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
    );

    final allProvider = substitutionsProvider(customFilter);

    final substitutionsAsync = ref.watch(_showTodayOnly ? todayProvider : allProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Substitutions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (_showTodayOnly) {
                ref.invalidate(todayProvider);
              } else {
                ref.invalidate(allProvider);
              }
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
            child: Row(
              children: [
                Switch.adaptive(
                  value: _showTodayOnly,
                  onChanged: (value) {
                    setState(() {
                      _showTodayOnly = value;
                    });
                  },
                ),
                const SizedBox(width: 8),
                const Text('Show today only'),
                const Spacer(),
                if (!_showTodayOnly)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectedDate = picked;
                        });
                        ref.invalidate(allProvider);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(DateFormat('dd MMM yyyy').format(_selectedDate)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: substitutionsAsync.when(
              data: (substitutions) {
                if (substitutions.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    if (_showTodayOnly) {
                      ref.invalidate(todayProvider);
                      await ref.read(todayProvider.future);
                    } else {
                      ref.invalidate(allProvider);
                      await ref.read(allProvider.future);
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    itemCount: substitutions.length,
                    itemBuilder: (context, index) {
                      final substitution = substitutions[index];
                      return _buildSubstitutionCard(substitution);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(error.toString(), todayProvider, allProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubstitutionCard(Substitution substitution) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(substitution.status);

    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz, color: statusColor),
              const SizedBox(width: 8),
              Text(
                'Period ${substitution.period}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  substitution.status.toUpperCase(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${substitution.subjectName} (${substitution.subjectCode})'),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16),
              const SizedBox(width: 4),
              Text('${substitution.originalTeacherName} → ${substitution.substituteTeacherName}'),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16),
              const SizedBox(width: 4),
              Text('${DateFormat('dd MMM').format(substitution.date)} • ${substitution.startTime} - ${substitution.endTime}'),
            ],
          ),
          if (substitution.notes?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              'Notes: ${substitution.notes}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: const [
        DashboardCard(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.check_circle_outline, size: 48, color: Colors.green),
                  SizedBox(height: 12),
                  Text('No substitutions scheduled'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(
    String message,
    FutureProvider<List<Substitution>> todayProvider,
    FutureProvider<List<Substitution>> allProvider,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              if (_showTodayOnly) {
                ref.invalidate(todayProvider);
              } else {
                ref.invalidate(allProvider);
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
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
      case 'completed':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }
}
