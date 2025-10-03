import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';

class AdminPeriodsScreen extends ConsumerStatefulWidget {
  const AdminPeriodsScreen({super.key});

  @override
  ConsumerState<AdminPeriodsScreen> createState() => _AdminPeriodsScreenState();
}

class _AdminPeriodsScreenState extends ConsumerState<AdminPeriodsScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final periodsAsync = ref.watch(periodConfigurationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Period Configuration'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(periodConfigurationProvider),
          ),
        ],
      ),
      floatingActionButton: periodsAsync.maybeWhen(
        data: (periods) => FloatingActionButton.extended(
          onPressed: () => _openEditSheet(periods),
          icon: const Icon(Icons.edit),
          label: const Text('Edit Periods'),
        ),
        orElse: () => null,
      ),
      body: periodsAsync.when(
        data: (periods) {
          if (periods.isEmpty) {
            return const _EmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            itemCount: periods.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final period = periods[index];
              final label = _readString(period, ['name', 'label', 'title']) ?? 'Period ${index + 1}';
              final start = _readString(period, ['start_time', 'startTime', 'start']) ?? '--';
              final end = _readString(period, ['end_time', 'endTime', 'end']) ?? '--';
              final duration = _readString(period, ['duration', 'length']);

              final subtitle = duration != null && duration.isNotEmpty
                  ? '$start → $end • $duration'
                  : '$start → $end';

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(label),
                  subtitle: Text(subtitle),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(
          message: 'Failed to load period configuration',
          details: error.toString(),
          onRetry: () => ref.invalidate(periodConfigurationProvider),
        ),
      ),
    );
  }

  void _openEditSheet(List<Map<String, dynamic>> periods) {
    final editable = [
      for (final period in periods) Map<String, dynamic>.from(period),
    ];
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppConstants.defaultPadding,
            right: AppConstants.defaultPadding,
            top: AppConstants.defaultPadding,
            bottom: AppConstants.defaultPadding + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_calendar),
                    const SizedBox(width: 12),
                    Text(
                      'Edit Periods',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: editable.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final period = editable[index];
                      return _PeriodEditorTile(
                        index: index,
                        period: period,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                await _savePeriods(sheetContext, editable);
                              },
                        icon: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save),
                        label: Text(_isSaving ? 'Saving...' : 'Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _savePeriods(BuildContext sheetContext, List<Map<String, dynamic>> periods) async {
    setState(() {
      _isSaving = true;
    });

    final repository = ref.read(scheduleRepositoryProvider);

    try {
      await repository.updatePeriodConfiguration(periods);
      if (!mounted) return;
      Navigator.of(sheetContext).pop();
      ref.invalidate(periodConfigurationProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Period configuration updated')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  static String? _readString(Map<String, dynamic> data, List<String> candidates) {
    for (final key in candidates) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}

class _PeriodEditorTile extends StatelessWidget {
  const _PeriodEditorTile({
    required this.index,
    required this.period,
  });

  final int index;
  final Map<String, dynamic> period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Period ${index + 1}',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _readString(period, ['name', 'label', 'title']) ?? '',
              decoration: const InputDecoration(
                labelText: 'Label',
                prefixIcon: Icon(Icons.abc),
              ),
              onChanged: (value) {
                period['name'] = value.trim();
                period['label'] = value.trim();
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _readString(period, ['start_time', 'startTime', 'start']) ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Start Time (HH:MM)',
                      prefixIcon: Icon(Icons.schedule),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Start time required';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      final trimmed = value.trim();
                      period['start_time'] = trimmed;
                      period['startTime'] = trimmed;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: _readString(period, ['end_time', 'endTime', 'end']) ?? '',
                    decoration: const InputDecoration(
                      labelText: 'End Time (HH:MM)',
                      prefixIcon: Icon(Icons.schedule_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'End time required';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      final trimmed = value.trim();
                      period['end_time'] = trimmed;
                      period['endTime'] = trimmed;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _readString(period, ['duration', 'length']) ?? '',
              decoration: const InputDecoration(
                labelText: 'Duration (optional)',
                prefixIcon: Icon(Icons.timelapse),
              ),
              onChanged: (value) {
                final trimmed = value.trim();
                period['duration'] = trimmed;
                period['length'] = trimmed;
              },
            ),
          ],
        ),
      ),
    );
  }

  static String? _readString(Map<String, dynamic> data, List<String> candidates) {
    for (final key in candidates) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.schedule, size: 56, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No period configuration found.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text('Use the "Edit Periods" button to create one.'),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.details,
    required this.onRetry,
  });

  final String message;
  final String details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              details,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
