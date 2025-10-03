import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';

class AdminSubjectFormSheet extends ConsumerStatefulWidget {
  const AdminSubjectFormSheet({
    super.key,
    this.existing,
    this.initialDepartmentId,
    this.initialYear,
    required this.filters,
    required this.onSuccess,
  });

  final Subject? existing;
  final String? initialDepartmentId;
  final int? initialYear;
  final SubjectFilters filters;
  final void Function(String message) onSuccess;

  @override
  ConsumerState<AdminSubjectFormSheet> createState() => _AdminSubjectFormSheetState();
}

class _AdminSubjectFormSheetState extends ConsumerState<AdminSubjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _creditsController;
  String? _selectedDepartmentId;
  int? _selectedYear;
  int? _selectedSemester;

  bool get _isEditMode => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _codeController = TextEditingController(text: existing?.code ?? '');
    _creditsController = TextEditingController(
      text: existing != null ? existing.credits.toString() : '4',
    );
    _selectedDepartmentId = existing?.departmentId ?? widget.initialDepartmentId;
    _selectedYear = existing != null ? int.tryParse(existing.year) : widget.initialYear ?? 1;
    _selectedSemester = existing != null ? int.tryParse(existing.semester) : 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _creditsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final departmentsAsync = ref.watch(departmentsProvider);
    final subjectState = ref.watch(subjectNotifierProvider);

    return SafeArea(
      child: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditMode ? 'Edit Subject' : 'Create Subject',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              departmentsAsync.when(
                data: (departments) {
                  if (_selectedDepartmentId == null && departments.isNotEmpty) {
                    _selectedDepartmentId = departments.first.id;
                  }
                  return _buildForm(theme, departments, subjectState.isLoading);
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Failed to load departments'),
                      const SizedBox(height: 8),
                      Text(error.toString()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(ThemeData theme, List<Department> departments, bool isSubmitting) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: _selectedDepartmentId,
            borderRadius: BorderRadius.circular(12),
            decoration: const InputDecoration(
              labelText: 'Department',
              border: OutlineInputBorder(),
            ),
            items: departments
                .map(
                  (dept) => DropdownMenuItem(
                    value: dept.id,
                    child: Text(dept.name),
                  ),
                )
                .toList(),
            onChanged: isSubmitting ? null : (value) => setState(() => _selectedDepartmentId = value),
            validator: (value) => (value == null || value.isEmpty) ? 'Select a department' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _selectedYear,
            decoration: const InputDecoration(
              labelText: 'Year',
              border: OutlineInputBorder(),
            ),
            items: List.generate(4, (index) {
              final year = index + 1;
              return DropdownMenuItem(
                value: year,
                child: Text('Year $year'),
              );
            }),
            onChanged: isSubmitting ? null : (value) => setState(() => _selectedYear = value),
            validator: (value) => value == null ? 'Select year' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _selectedSemester,
            decoration: const InputDecoration(
              labelText: 'Semester',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 1, child: Text('Semester 1')),
              DropdownMenuItem(value: 2, child: Text('Semester 2')),
            ],
            onChanged: isSubmitting ? null : (value) => setState(() => _selectedSemester = value),
            validator: (value) => value == null ? 'Select semester' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Subject Name',
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            validator: (value) => value == null || value.trim().isEmpty ? 'Enter subject name' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _codeController,
            decoration: const InputDecoration(
              labelText: 'Subject Code',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: (value) => value == null || value.trim().isEmpty ? 'Enter subject code' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _creditsController,
            decoration: const InputDecoration(
              labelText: 'Credits',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Enter credits';
              final credits = int.tryParse(value);
              if (credits == null || credits <= 0) return 'Credits must be a positive number';
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: isSubmitting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.onPrimary,
                      ),
                    )
                  : Icon(_isEditMode ? Icons.save : Icons.add),
              label: Text(_isEditMode ? 'Save Changes' : 'Create Subject'),
              onPressed: isSubmitting ? null : _handleSubmit,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final notifier = ref.read(subjectNotifierProvider.notifier);
    final filters = widget.filters;

    await (_isEditMode
        ? notifier.updateSubject(
            id: widget.existing!.id,
            name: _nameController.text.trim(),
            code: _codeController.text.trim(),
            departmentId: _selectedDepartmentId!,
            year: _selectedYear!,
            semester: _selectedSemester!,
            credits: int.parse(_creditsController.text.trim()),
            filters: filters,
          )
        : notifier.createSubject(
            name: _nameController.text.trim(),
            code: _codeController.text.trim(),
            departmentId: _selectedDepartmentId!,
            year: _selectedYear!,
            semester: _selectedSemester!,
            credits: int.parse(_creditsController.text.trim()),
            filters: filters,
          ));

    final state = ref.read(subjectNotifierProvider);

    if (state.error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!)),
      );
      return;
    }

    final message = state.successMessage ?? (_isEditMode ? 'Subject updated' : 'Subject created');
    ref.read(subjectNotifierProvider.notifier).clearMessages();

    widget.onSuccess(message);
  }
}
