import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/section_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../widgets/create_section_sheet.dart';
import '../widgets/subject_manager_sheet.dart';

class AdminTimetableScreen extends ConsumerStatefulWidget {
  const AdminTimetableScreen({super.key});

  @override
  ConsumerState<AdminTimetableScreen> createState() => _AdminTimetableScreenState();
}

class _AdminTimetableScreenState extends ConsumerState<AdminTimetableScreen> {
  String? _selectedDepartmentId;
  int _selectedYear = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final departmentsAsync = ref.watch(departmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable Management'),
      ),
      body: Column(
        children: [
          // Filters
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Department & Year',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Department Dropdown
                    Expanded(
                      flex: 2,
                      child: departmentsAsync.when(
                        data: (departments) {
                          return DropdownButtonFormField<String>(
                            value: _selectedDepartmentId,
                            decoration: const InputDecoration(
                              labelText: 'Department',
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items: departments.map((dept) {
                              return DropdownMenuItem(
                                value: dept.id,
                                child: Text(dept.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDepartmentId = value;
                              });
                            },
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => const Text('Error loading departments'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Year Dropdown
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _selectedYear,
                        decoration: const InputDecoration(
                          labelText: 'Year',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: List.generate(4, (index) {
                          final year = index + 1;
                          return DropdownMenuItem(
                            value: year,
                            child: Text('Year $year'),
                          );
                        }),
                        onChanged: (value) {
                          setState(() {
                            _selectedYear = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Manage Subjects'),
                    onPressed: _selectedDepartmentId == null
                        ? null
                        : () => _openSubjectManager(
                              departmentId: _selectedDepartmentId!,
                              year: _selectedYear,
                            ),
                  ),
                ),
              ],
            ),
          ),

          // Timetable Display
          Expanded(
            child: _selectedDepartmentId == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_month,
                          size: 64,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select a department to view timetable',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : _buildTimetableView(),
          ),
        ],
      ),
      floatingActionButton: _selectedDepartmentId == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showCreateSectionSheet(
                departmentId: _selectedDepartmentId!,
                year: _selectedYear,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Create Section'),
            ),
    );
  }

  Future<void> _openSubjectManager({required String departmentId, required int year}) async {
    final filters = SubjectFilters(
      departmentId: departmentId,
      year: year.toString(),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: AdminSubjectManagerSheet(
            filters: filters,
            departmentId: departmentId,
            year: year,
            onChanged: () {
              ref.invalidate(subjectsProvider(filters));
              ref.invalidate(sectionsProvider(
                SectionFilters(
                  departmentId: departmentId,
                  year: year.toString(),
                ),
              ));
            },
          ),
        );
      },
    );
  }

  void _showCreateSectionSheet({required String departmentId, required int year}) {
    final rootContext = context;
    final filters = SectionFilters(
      departmentId: departmentId,
      year: year.toString(),
    );

    showModalBottomSheet(
      context: rootContext,
      isScrollControlled: true,
      builder: (modalContext) => FractionallySizedBox(
        heightFactor: 0.9,
        child: AdminCreateSectionSheet(
          departmentId: departmentId,
          initialYear: year,
          onCreated: () {
            Navigator.of(modalContext).pop();
            ref.invalidate(sectionsProvider(filters));
            ScaffoldMessenger.of(rootContext).showSnackBar(
              const SnackBar(
                content: Text('Section created successfully'),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTimetableView() {
    final sectionsAsync = ref.watch(sectionsProvider(
      SectionFilters(
        departmentId: _selectedDepartmentId,
        year: _selectedYear.toString(),
      ),
    ));

    return sectionsAsync.when(
      data: (sections) {
        if (sections.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No sections found'),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _selectedDepartmentId == null
                      ? null
                      : () => _showCreateSectionSheet(
                            departmentId: _selectedDepartmentId!,
                            year: _selectedYear,
                          ),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Section'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          itemCount: sections.length,
          itemBuilder: (context, index) {
            final section = sections[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text('Y${section.year}'),
                ),
                title: Text(
                  section.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Year ${section.year}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openTimetableEditor(section),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDaySchedule('Monday'),
                        const Divider(),
                        _buildDaySchedule('Tuesday'),
                        const Divider(),
                        _buildDaySchedule('Wednesday'),
                        const Divider(),
                        _buildDaySchedule('Thursday'),
                        const Divider(),
                        _buildDaySchedule('Friday'),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => _openTimetableEditor(section),
                              icon: const Icon(Icons.edit),
                              label: const Text('Manage Timetable'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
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
              onPressed: () {
                ref.invalidate(sectionsProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySchedule(String day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              day,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPeriodChip('Math', '09:00-10:00'),
                _buildPeriodChip('Physics', '10:00-11:00'),
                _buildPeriodChip('Chemistry', '11:00-12:00'),
                _buildPeriodChip('Break', '12:00-01:00', isBreak: true),
                _buildPeriodChip('English', '01:00-02:00'),
                _buildPeriodChip('Lab', '02:00-04:00'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String subject, String time, {bool isBreak = false}) {
    return Chip(
      label: Text(
        '$subject\n$time',
        style: TextStyle(
          fontSize: 10,
          color: isBreak ? Colors.grey : null,
        ),
        textAlign: TextAlign.center,
      ),
      backgroundColor: isBreak ? Colors.grey[200] : Colors.blue[50],
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }

  void _openTimetableEditor(Section section) {
    if (!mounted) {
      return;
    }

    context.pushNamed(
      'admin-timetable-editor',
      extra: {
        'sectionId': section.id,
        'sectionName': section.name,
        'departmentId': _selectedDepartmentId,
        'year': _selectedYear,
      },
    );
  }
}
