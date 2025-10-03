import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/section_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../widgets/create_section_sheet.dart';

class AdminSectionsScreen extends ConsumerStatefulWidget {
  const AdminSectionsScreen({super.key});

  @override
  ConsumerState<AdminSectionsScreen> createState() => _AdminSectionsScreenState();
}

class _AdminSectionsScreenState extends ConsumerState<AdminSectionsScreen> {
  String? _selectedDepartmentId;
  int? _selectedYear;
  String? _searchQuery;

  bool _isDeleting = false;

  SectionFilters _currentFilters() {
    return SectionFilters(
      departmentId: _selectedDepartmentId,
      year: _selectedYear?.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final departmentsAsync = ref.watch(departmentsProvider);
    final filters = _currentFilters();
    final sectionsAsync = ref.watch(sectionsProvider(filters));
    final departmentLookup = departmentsAsync.maybeWhen(
      data: (departments) => {
        for (final dept in departments) dept.id: dept.name,
      },
      orElse: () => const <String, String>{},
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Section Management'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(sectionsProvider(filters));
            },
          ),
        ],
      ),
      floatingActionButton: _selectedDepartmentId == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openCreateSectionSheet(filters),
              label: const Text('Add Section'),
              icon: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filters',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                departmentsAsync.when(
                  data: (departments) {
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
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('All Departments'),
                              ),
                              ...departments.map(
                                (dept) => DropdownMenuItem(
                                  value: dept.id,
                                  child: Text(dept.name),
                                ),
                              ),
                            ],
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
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('All Years'),
                              ),
                              ...List.generate(6, (index) {
                                final year = index + 1;
                                return DropdownMenuItem(
                                  value: year,
                                  child: Text('Year $year'),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedYear = value;
                              });
                            },
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Failed to load departments: $error',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => ref.invalidate(departmentsProvider),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by name or semester',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: _searchQuery != null && _searchQuery!.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchQuery = null;
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.isEmpty ? null : value.toLowerCase();
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: sectionsAsync.when(
              data: (sections) {
                final filtered = _applySearch(sections, departmentLookup);
                if (filtered.isEmpty) {
                  return const _EmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(sectionsProvider(filters));
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.defaultPadding,
                      vertical: AppConstants.defaultPadding / 2,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final section = filtered[index];
                      final departmentName = departmentLookup[section.departmentId];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text('Y${section.year}'),
                          ),
                          title: Text(section.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Department: ${section.departmentName ?? departmentName ?? 'Unknown'}'),
                              if (section.semester != null && section.semester!.isNotEmpty)
                                Text('Semester: ${section.semester}'),
                              Text('Students: ${section.totalStudents} / ${section.maxCapacity}'),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              switch (value) {
                                case 'timetable':
                                  _openTimetableEditor(section);
                                  break;
                                case 'edit':
                                  _showEditSectionDialog(section, filters);
                                  break;
                                case 'delete':
                                  _confirmDelete(section, filters);
                                  break;
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'timetable',
                                child: Row(
                                  children: [
                                    Icon(Icons.schedule, size: 18),
                                    SizedBox(width: 8),
                                    Text('Manage Timetable'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 18),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 18, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          onTap: () => _openTimetableEditor(section),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _ErrorState(
                message: 'Failed to load sections',
                details: error.toString(),
                onRetry: () => ref.invalidate(sectionsProvider(filters)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openCreateSectionSheet(SectionFilters filters) {
    final departmentId = _selectedDepartmentId;
    if (departmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a department first.')),
      );
      return;
    }

    final year = _selectedYear ?? 1;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return AdminCreateSectionSheet(
          departmentId: departmentId,
          initialYear: year,
          onCreated: () {
            if (!mounted) return;
            Navigator.of(sheetContext).pop();
            ref.invalidate(sectionsProvider(filters));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Section created successfully')),
            );
          },
        );
      },
    );
  }

  void _openTimetableEditor(Section section) {
    if (!mounted) {
      return;
    }

    GoRouter.of(context).pushNamed(
      'admin-timetable-editor',
      extra: {
        'sectionId': section.id,
        'sectionName': section.name,
        'departmentId': section.departmentId,
        'year': section.year,
      },
    );
  }

  Future<void> _showEditSectionDialog(Section section, SectionFilters filters) async {
    final nameController = TextEditingController(text: section.name);
    final semesterController = TextEditingController(text: section.semester ?? '');
    final capacityController = TextEditingController(text: section.maxCapacity.toString());
    int selectedYear = section.year;
    String? selectedDepartmentId = section.departmentId;

    final departments = await ref.read(departmentsProvider.future);

    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Section'),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedDepartmentId,
                      decoration: const InputDecoration(labelText: 'Department'),
                      items: departments
                          .map(
                            (dept) => DropdownMenuItem(
                              value: dept.id,
                              child: Text(dept.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        selectedDepartmentId = value;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Section Name'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Section name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: selectedYear,
                      decoration: const InputDecoration(labelText: 'Year'),
                      items: List.generate(6, (index) {
                        final year = index + 1;
                        return DropdownMenuItem(
                          value: year,
                          child: Text('Year $year'),
                        );
                      }),
                      onChanged: (value) {
                        if (value != null) {
                          selectedYear = value;
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: semesterController,
                      decoration: const InputDecoration(labelText: 'Semester'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: capacityController,
                      decoration: const InputDecoration(labelText: 'Capacity'),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) {
                  return;
                }
                final repository = ref.read(academicRepositoryProvider);
                final capacity = int.tryParse(capacityController.text.trim());
                final payload = <String, dynamic>{
                  'department_id': selectedDepartmentId ?? section.departmentId,
                  'name': nameController.text.trim(),
                  'year': selectedYear,
                };
                final semester = semesterController.text.trim();
                if (semester.isNotEmpty) {
                  payload['semester'] = semester;
                }
                if (capacity != null && capacity > 0) {
                  payload['max_capacity'] = capacity;
                }

                try {
                  await repository.updateSection(section.id, payload);
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop();
                  ref.invalidate(sectionsProvider(filters));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Section updated successfully')),
                  );
                } catch (error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(Section section, SectionFilters filters) async {
    if (_isDeleting) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Section'),
        content: Text('Are you sure you want to delete ${section.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    final repository = ref.read(academicRepositoryProvider);

    try {
      await repository.deleteSection(section.id);
      if (!mounted) return;
      ref.invalidate(sectionsProvider(filters));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${section.name} deleted')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  List<Section> _applySearch(List<Section> sections, Map<String, String> departmentLookup) {
    final query = _searchQuery?.trim().toLowerCase();
    if (query == null || query.isEmpty) {
      return sections;
    }

    return sections.where((section) {
      final tokens = [
        section.name,
        section.semester,
        section.departmentName ?? departmentLookup[section.departmentId],
      ]
          .whereType<String>()
          .map((value) => value.toLowerCase())
          .toList();

      return tokens.any((value) => value.contains(query));
    }).toList();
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
            const Icon(Icons.class_, size: 56, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No sections found for the selected filters.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text('Adjust filters or add a new section.'),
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
