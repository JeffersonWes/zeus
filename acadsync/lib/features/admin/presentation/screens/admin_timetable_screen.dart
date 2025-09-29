import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../academic/presentation/providers/academic_providers.dart';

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
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateTimetableDialog,
            tooltip: 'Generate Timetable',
          ),
        ],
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
                  onPressed: () {
                    // TODO: Navigate to create section
                  },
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
                  onPressed: () => _showEditTimetableDialog(section.id, section.name),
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
                              onPressed: () => _showEditTimetableDialog(section.id, section.name),
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit Timetable'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _generateTimetable(section.id),
                              icon: const Icon(Icons.auto_awesome),
                              label: const Text('Auto Generate'),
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

  void _showCreateTimetableDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Timetable'),
        content: const Text(
          'This will generate a new timetable for the selected department and year. '
          'Existing timetables will be overwritten.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Timetable generation started'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  void _showEditTimetableDialog(String sectionId, String sectionName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Timetable - $sectionName'),
        content: const Text(
          'Timetable editor will be opened here. '
          'You can add, edit, or remove periods for each day.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Navigate to timetable editor
            },
            child: const Text('Open Editor'),
          ),
        ],
      ),
    );
  }

  void _generateTimetable(String sectionId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Auto Generate Timetable'),
        content: const Text(
          'This will automatically generate an optimized timetable based on '
          'available teachers, subjects, and constraints.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Auto-generating timetable...'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }
}
