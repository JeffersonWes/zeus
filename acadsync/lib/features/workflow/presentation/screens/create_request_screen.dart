import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/workflow_repository.dart';
import '../providers/workflow_providers.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key, required this.requestType});

  final String requestType;

  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _reasonController = TextEditingController();
  DateTimeRange? _dateRange;
  bool _isSubmitting = false;

  WorkflowRepository get _repository => ref.read(workflowRepositoryProvider);

  bool get _isOnDuty => widget.requestType.toLowerCase() == 'onduty';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeLabel = _isOnDuty ? 'On-duty' : 'Leave';

    return Scaffold(
      appBar: AppBar(
        title: Text('New $typeLabel Request'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please provide a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                if (_isOnDuty) ...[
                  TextFormField(
                    controller: _reasonController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Reason / Purpose',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (_isOnDuty && (value == null || value.trim().isEmpty)) {
                        return 'Please provide a reason for the on-duty request';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                _buildDateSelector(theme),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              theme.colorScheme.onPrimary,
                            ),
                          ),
                        )
                      : const Icon(Icons.send),
                  label: const Text('Submit Request'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(ThemeData theme) {
    final dateText = _dateRange == null
        ? 'Select date range'
        : '${DateFormat('dd MMM yyyy').format(_dateRange!.start)} → ${DateFormat('dd MMM yyyy').format(_dateRange!.end)}';

    return OutlinedButton.icon(
      onPressed: _pickDateRange,
      icon: const Icon(Icons.calendar_today_outlined),
      label: Text(dateText),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: AppConstants.smallPadding,
        ),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _dateRange ?? DateTimeRange(start: now, end: now.add(const Duration(days: 1))),
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateRange == null) {
      _showSnackBar('Please select a date range');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final user = ref.read(currentUserProvider);
    final payload = <String, dynamic>{
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'from_date': DateFormat('yyyy-MM-dd').format(_dateRange!.start),
      'to_date': DateFormat('yyyy-MM-dd').format(_dateRange!.end),
      'total_days': _dateRange!.duration.inDays + 1,
      'type': widget.requestType,
      'attachments': <String>[],
    };

    if (_isOnDuty) {
      payload['reason'] = _reasonController.text.trim();
    }

    if (user != null) {
      payload['student_id'] = user.id;
      if (user.profile?.sectionId != null) {
        payload['section_id'] = user.profile!.sectionId;
      }
    }

    try {
      if (_isOnDuty) {
        await _repository.createOnDutyRequest(payload);
      } else {
        await _repository.createLeaveRequest(payload);
      }

      if (!mounted) return;
      _showSnackBar('Request submitted successfully');
      Navigator.of(context).pop(true);
    } catch (error) {
      _showSnackBar(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
