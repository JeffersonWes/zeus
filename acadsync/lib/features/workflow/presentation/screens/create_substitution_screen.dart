import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../../../admin/presentation/providers/user_management_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/workflow_providers.dart';

class CreateSubstitutionScreen extends ConsumerStatefulWidget {
  const CreateSubstitutionScreen({super.key});

  @override
  ConsumerState<CreateSubstitutionScreen> createState() => _CreateSubstitutionScreenState();
}

class _CreateSubstitutionScreenState extends ConsumerState<CreateSubstitutionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  String? _selectedSectionId;
  String? _selectedSubjectId;
  String? _selectedSubstituteTeacherId;
  int _selectedPeriod = 1;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final departmentId = user?.profile?.departmentId;
    final substitutionState = ref.watch(substitutionNotifierProvider);
    final teachersAsync = ref.watch(usersByRoleProvider('teacher'));

    ref.listen<WorkflowState>(substitutionNotifierProvider, (previous, next) {
      if (!mounted) return;

      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!.replaceFirst('Exception: ', '')),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        ref.read(substitutionNotifierProvider.notifier).clearMessages();
      } else if (next.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        ref.read(substitutionNotifierProvider.notifier).clearMessages();
        Navigator.pop(context, true);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Substitution'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Card
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Request a substitute teacher for your class when you\'re unable to attend.',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Date Selection
              Text(
                'Date',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate),
                        style: theme.textTheme.bodyLarge,
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Period Selection
              Text(
                'Period',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: _selectedPeriod,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.schedule),
                ),
                items: List.generate(8, (index) {
                  final period = index + 1;
                  return DropdownMenuItem(
                    value: period,
                    child: Text('Period $period'),
                  );
                }),
                onChanged: (value) {
                  setState(() {
                    _selectedPeriod = value!;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Section Selection
              if (departmentId != null) ...[
                Text(
                  'Section',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ref.watch(sectionsProvider(SectionFilters(departmentId: departmentId))).when(
                  data: (sections) {
                    return DropdownButtonFormField<String>(
                      value: _selectedSectionId,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.class_),
                        hintText: 'Select section',
                      ),
                      items: sections.map((section) {
                        return DropdownMenuItem(
                          value: section.id,
                          child: Text('${section.name} - Year ${section.year}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSectionId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a section';
                        }
                        return null;
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const Text('Error loading sections'),
                ),
                const SizedBox(height: 24),
              ],

              // Subject Selection
              if (departmentId != null) ...[
                Text(
                  'Subject',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ref.watch(subjectsProvider(SubjectFilters(departmentId: departmentId))).when(
                  data: (subjects) {
                    return DropdownButtonFormField<String>(
                      value: _selectedSubjectId,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.book),
                        hintText: 'Select subject',
                      ),
                      items: subjects.map((subject) {
                        return DropdownMenuItem(
                          value: subject.id,
                          child: Text('${subject.name} (${subject.code})'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSubjectId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a subject';
                        }
                        return null;
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const Text('Error loading subjects'),
                ),
                const SizedBox(height: 24),
              ],

              // Substitute Teacher Selection
              Text(
                'Substitute Teacher (Optional)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              teachersAsync.when(
                data: (teachers) {
                  final filteredTeachers = teachers
                      .where((teacher) =>
                          teacher.id != user?.id &&
                          (departmentId == null ||
                              teacher.profile?.departmentId == departmentId))
                      .toList()
                    ..sort((a, b) => a.name.compareTo(b.name));

                  final items = <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Assign later (auto)', overflow: TextOverflow.ellipsis),
                    ),
                    ...filteredTeachers.map(
                      (teacher) => DropdownMenuItem<String?>(
                        value: teacher.id,
                        child: Text(
                          teacher.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ];

                  return DropdownButtonFormField<String?>(
                    value: _selectedSubstituteTeacherId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                      hintText: 'Select substitute teacher',
                    ),
                    items: items,
                    onChanged: (value) {
                      setState(() {
                        _selectedSubstituteTeacherId = value;
                      });
                    },
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => DropdownButtonFormField<String?>(
                  value: _selectedSubstituteTeacherId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                    hintText: 'Failed to load teachers (assign later)',
                  ),
                  items: const [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Assign later (auto)'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedSubstituteTeacherId = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Reason
              Text(
                'Reason',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter reason for substitution',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a reason';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: substitutionState.isLoading ? null : _submitSubstitution,
                  child: substitutionState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Create Substitution Request',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitSubstitution() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedSectionId == null || _selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select section and subject'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await ref.read(substitutionNotifierProvider.notifier).createSubstitution(
          date: _selectedDate,
          period: _selectedPeriod,
          sectionId: _selectedSectionId!,
          subjectId: _selectedSubjectId!,
          substituteTeacherId: _selectedSubstituteTeacherId,
          reason: _reasonController.text.trim(),
        );
  }
}
