import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../widgets/subject_form_sheet.dart';

class AdminSubjectsScreen extends ConsumerStatefulWidget {
  const AdminSubjectsScreen({super.key});

  @override
  ConsumerState<AdminSubjectsScreen> createState() => _AdminSubjectsScreenState();
}

class _AdminSubjectsScreenState extends ConsumerState<AdminSubjectsScreen> {
  String? _selectedDepartmentId;
  int _selectedYear = 1;
  int _selectedSemester = 1;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final departmentsAsync = ref.watch(departmentsProvider);
    final filters = SubjectFilters(
      departmentId: _selectedDepartmentId,
      year: _selectedYear.toString(),
      semester: _selectedSemester.toString(),
    );
    final subjectsAsync = ref.watch(subjectsProvider(filters));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(departmentsProvider);
              ref.invalidate(subjectsProvider(filters));
            },
          ),
        ],
      ),
      floatingActionButton: (_selectedDepartmentId == null)
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openSubjectForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Subject'),
            ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            _buildFilters(context, departmentsAsync),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search by name or code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: subjectsAsync.when(
                data: (subjects) => _buildSubjectList(context, subjects),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _ErrorState(
                  message: 'Failed to load subjects',
                  details: error.toString(),
                  onRetry: () => ref.invalidate(subjectsProvider(filters)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context, AsyncValue<List<Department>> departmentsAsync) {
    return departmentsAsync.when(
      data: (departments) {
        if (departments.isNotEmpty) {
          _selectedDepartmentId ??= departments.first.id;
        }
        return Row(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                value: _selectedDepartmentId,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  border: OutlineInputBorder(),
                ),
                items: departments
                    .map((dept) => DropdownMenuItem(
                          value: dept.id,
                          child: Text(dept.name),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDepartmentId = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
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
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedYear = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                value: _selectedSemester,
                decoration: const InputDecoration(
                  labelText: 'Semester',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Semester 1')),
                  DropdownMenuItem(value: 2, child: Text('Semester 2')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedSemester = value;
                  });
                },
              ),
            ),
          ],
        );
      },
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Failed to load departments'),
          const SizedBox(height: 8),
          Text(error.toString()),
        ],
      ),
    );
  }

  Widget _buildSubjectList(BuildContext context, List<Subject> subjects) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? subjects
        : subjects.where((subject) {
            final values = [subject.name, subject.code]
                .whereNotNull()
                .map((e) => e.toLowerCase())
                .toList();
            return values.any((value) => value.contains(query));
          }).toList();

    if (filtered.isEmpty) {
      return const _EmptySubjectsState();
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final subject = filtered[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              subject.code.length >= 2 ? subject.code.substring(0, 2).toUpperCase() : subject.code,
            ),
          ),
          title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('Code ${subject.code} • Semester ${subject.semester} • Credits ${subject.credits}'),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  _openSubjectForm(context, subject: subject);
                  break;
                case 'delete':
                  _confirmDelete(context, subject);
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
  }

  Future<void> _openSubjectForm(BuildContext context, {Subject? subject}) async {
    final departmentId = _selectedDepartmentId;
    if (departmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a department first.')),
      );
      return;
    }

    final filters = SubjectFilters(
      departmentId: departmentId,
      year: _selectedYear.toString(),
      semester: _selectedSemester.toString(),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return AdminSubjectFormSheet(
          existing: subject,
          initialDepartmentId: departmentId,
          initialYear: _selectedYear,
          filters: filters,
          onSuccess: (message) {
            ref.invalidate(subjectsProvider(filters));
            if (!mounted) return;
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Subject subject) async {
    final filters = SubjectFilters(
      departmentId: _selectedDepartmentId,
      year: _selectedYear.toString(),
      semester: _selectedSemester.toString(),
    );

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
    await notifier.deleteSubject(id: subject.id, filters: filters);

    final state = ref.read(subjectNotifierProvider);
    if (!mounted) return;
    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.successMessage ?? 'Subject deleted')),
      );
      ref.invalidate(subjectsProvider(filters));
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
            'No subjects found for the selected filters.',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Use the button below to add one.',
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
