import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import 'subject_form_sheet.dart';

class AdminSubjectManagerSheet extends ConsumerStatefulWidget {
  const AdminSubjectManagerSheet({
    super.key,
    required this.filters,
    required this.departmentId,
    required this.year,
    required this.onChanged,
  });

  final SubjectFilters filters;
  final String departmentId;
  final int year;
  final VoidCallback onChanged;

  @override
  ConsumerState<AdminSubjectManagerSheet> createState() => _AdminSubjectManagerSheetState();
}

class _AdminSubjectManagerSheetState extends ConsumerState<AdminSubjectManagerSheet> {
  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsProvider(widget.filters));
    final departmentAsync = ref.watch(departmentByIdProvider(widget.departmentId));

    final departmentName = departmentAsync.maybeWhen(
      data: (Department dept) => dept.name,
      orElse: () => widget.departmentId,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppConstants.defaultPadding,
          right: AppConstants.defaultPadding,
          top: AppConstants.defaultPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subjects',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            departmentAsync.when(
              data: (dept) => Text(
                'Department: ${dept.name}\nYear: ${widget.year}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              loading: () => Text(
                'Department: Loading...\nYear: ${widget.year}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              error: (_, __) => Text(
                'Department: $departmentName\nYear: ${widget.year}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: subjectsAsync.when(
                data: (subjects) {
                  if (subjects.isEmpty) {
                    return const _EmptySubjectsState();
                  }
                  return ListView.separated(
                    itemCount: subjects.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final subject = subjects[index];
                      return ListTile(
                        title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${subject.code} • Semester ${subject.semester} • Credits ${subject.credits}',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            switch (value) {
                              case 'edit':
                                _openSubjectForm(subject: subject);
                                break;
                              case 'delete':
                                _confirmDelete(subject);
                                break;
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: ListTile(
                                leading: Icon(Icons.edit_outlined),
                                title: Text('Edit'),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                leading: Icon(Icons.delete_outline, color: Colors.red),
                                title: Text('Delete', style: TextStyle(color: Colors.red)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _ErrorState(
                  message: 'Failed to load subjects',
                  details: error.toString(),
                  onRetry: () => ref.invalidate(subjectsProvider(widget.filters)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Subject'),
                  onPressed: () => _openSubjectForm(),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
          ],
        ),
      ),
    );
  }

  Future<void> _openSubjectForm({Subject? subject}) async {
    final rootContext = context;

    await showModalBottomSheet<void>(
      context: rootContext,
      isScrollControlled: true,
      builder: (sheetContext) {
        return AdminSubjectFormSheet(
          existing: subject,
          initialDepartmentId: widget.departmentId,
          initialYear: widget.year,
          filters: widget.filters,
          onSuccess: (message) {
            widget.onChanged();
            if (!mounted) return;
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(rootContext).showSnackBar(
              SnackBar(content: Text(message)),
            );
            ref.invalidate(subjectsProvider(widget.filters));
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(Subject subject) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Subject'),
        content: Text('Delete ${subject.name} (${subject.code})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    final notifier = ref.read(subjectNotifierProvider.notifier);
    await notifier.deleteSubject(id: subject.id, filters: widget.filters);

    final state = ref.read(subjectNotifierProvider);
    if (!mounted) return;
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!)),
      );
    } else {
      widget.onChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.successMessage ?? 'Subject deleted')),
      );
      ref.invalidate(departmentByIdProvider(widget.departmentId));
      ref.invalidate(subjectsProvider(widget.filters));
    }
    ref.read(subjectNotifierProvider.notifier).clearMessages();
  }
}

class _EmptySubjectsState extends StatelessWidget {
  const _EmptySubjectsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No subjects found for this department/year.',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap “Add Subject” to create one.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.details, required this.onRetry});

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
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(message, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(details, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
