import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../academic/presentation/providers/academic_providers.dart';

class AdminCreateSectionSheet extends ConsumerStatefulWidget {
  const AdminCreateSectionSheet({
    super.key,
    required this.departmentId,
    required this.initialYear,
    required this.onCreated,
  });

  final String departmentId;
  final int initialYear;
  final VoidCallback onCreated;

  @override
  ConsumerState<AdminCreateSectionSheet> createState() => _AdminCreateSectionSheetState();
}

class _AdminCreateSectionSheetState extends ConsumerState<AdminCreateSectionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _semesterController = TextEditingController();
  final _capacityController = TextEditingController();

  late int _selectedYear;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.initialYear;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _semesterController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppConstants.defaultPadding,
          right: AppConstants.defaultPadding,
          top: AppConstants.defaultPadding,
          bottom: viewInsets.bottom + AppConstants.defaultPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.class_),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Create Section',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Department linked to this section cannot be changed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Section Name *',
                      hintText: 'e.g., CSE-A',
                      prefixIcon: Icon(Icons.account_tree_outlined),
                    ),
                    textCapitalization: TextCapitalization.characters,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter section name';
                      }
                      if (value.trim().length > 20) {
                        return 'Section name is too long';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Year *',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    items: List.generate(6, (index) {
                      final year = index + 1;
                      return DropdownMenuItem(
                        value: year,
                        child: Text('Year $year'),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedYear = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _semesterController,
                    decoration: const InputDecoration(
                      labelText: 'Semester (optional)',
                      hintText: 'e.g., Semester 1',
                      prefixIcon: Icon(Icons.timelapse_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _capacityController,
                    decoration: const InputDecoration(
                      labelText: 'Max Capacity (optional)',
                      hintText: 'e.g., 60',
                      prefixIcon: Icon(Icons.people_outline),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(_isSubmitting ? 'Creating...' : 'Create Section'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final repository = ref.read(academicRepositoryProvider);

    final payload = <String, dynamic>{
      'department_id': widget.departmentId,
      'name': _nameController.text.trim(),
      'year': _selectedYear,
    };

    final semester = _semesterController.text.trim();
    if (semester.isNotEmpty) {
      payload['semester'] = semester;
    }

    final capacity = int.tryParse(_capacityController.text.trim());
    if (capacity != null && capacity > 0) {
      payload['max_capacity'] = capacity;
    }

    try {
      await repository.createSection(payload);
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _error = null;
      });
      try {
        widget.onCreated();
      } catch (callbackError, stackTrace) {
        debugPrint('AdminCreateSectionSheet onCreated callback failed: $callbackError');
        debugPrintStack(stackTrace: stackTrace);
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
      return;
    } catch (error, stackTrace) {
      if (!mounted) return;

      if (error is FormatException) {
        setState(() {
          _isSubmitting = false;
          _error = null;
        });
        debugPrint('AdminCreateSectionSheet parse fallback: ${error.message}');
        try {
          widget.onCreated();
        } catch (callbackError, stackTrace) {
          debugPrint('AdminCreateSectionSheet onCreated callback failed after FormatException: $callbackError');
          debugPrintStack(stackTrace: stackTrace);
          if (mounted) {
            Navigator.of(context).pop();
          }
        }
        return;
      }

      debugPrint('AdminCreateSectionSheet create error: $error (${error.runtimeType})');
      debugPrintStack(stackTrace: stackTrace);

      final message = error is String && error.trim().isEmpty
          ? null
          : error.toString().trim().isEmpty
              ? null
              : error.toString().trim();

      setState(() {
        _error = message ?? 'An unexpected error occurred. Please try again.';
        _isSubmitting = false;
      });
    }
  }
}
