import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/schedule_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';

class AdminTimetableEditorScreen extends ConsumerStatefulWidget {
  const AdminTimetableEditorScreen({
    super.key,
    this.sectionId,
    this.sectionName,
    this.departmentId,
    this.year,
  });

  final String? sectionId;
  final String? sectionName;
  final String? departmentId;
  final int? year;

  @override
  ConsumerState<AdminTimetableEditorScreen> createState() => _AdminTimetableEditorScreenState();
}

class _AdminTimetableEditorScreenState extends ConsumerState<AdminTimetableEditorScreen> {
  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  String _selectedDay = _days.first;
  Schedule? _selectedSchedule;

  @override
  Widget build(BuildContext context) {
    final sectionId = widget.sectionId;
    final resolvedSectionName = widget.sectionName ?? 'Section';

    if (sectionId == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Manage $resolvedSectionName')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Text(
              'Section details are missing. Please reopen this editor from a section entry.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final timetableFilters = TimetableFilters(sectionId: sectionId);
    final timetableAsync = ref.watch(timetableProvider(timetableFilters));

    final subjectFilters = SubjectFilters(
      departmentId: widget.departmentId,
      year: widget.year?.toString(),
    );
    final subjectsAsync = ref.watch(subjectsProvider(subjectFilters));
    final subjects = subjectsAsync.asData?.value ?? const <Subject>[];

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage $resolvedSectionName'),
        actions: [
          IconButton(
            tooltip: 'Refresh timetable',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(timetableProvider(timetableFilters)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Period'),
        onPressed: subjectsAsync.isLoading && subjects.isEmpty
            ? null
            : () => _openPeriodSheet(
                  sectionId: sectionId,
                  dayOfWeek: _selectedDay,
                  subjects: subjects,
                ),
      ),
      body: timetableAsync.when(
        data: (rawTimetable) {
          final scheduleEntries = (rawTimetable['schedule'] as List<dynamic>?) ?? const [];
          final grouped = _groupSchedules(scheduleEntries);
          final daySchedules = grouped[_selectedDay] ?? const <Schedule>[];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.25),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                  vertical: 12,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _days.map((day) {
                      final selected = day == _selectedDay;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(day),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedDay = day;
                              _selectedSchedule = null;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(
                child: daySchedules.isEmpty
                    ? _EmptyTimetableMessage(day: _selectedDay)
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppConstants.defaultPadding),
                        itemCount: daySchedules.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final schedule = daySchedules[index];
                          final isSelected = schedule.id == _selectedSchedule?.id;

                          return Card(
                            elevation: isSelected ? 4 : 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.transparent,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              title: Text(schedule.subjectName,
                                  style: Theme.of(context).textTheme.titleMedium),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('${schedule.startTime} • ${schedule.endTime}'),
                                  Text('Teacher: ${schedule.teacherName}'),
                                  Text('Room: ${schedule.room}'),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  switch (value) {
                                    case 'edit':
                                      _openPeriodSheet(
                                        sectionId: sectionId,
                                        dayOfWeek: _selectedDay,
                                        subjects: subjects,
                                        existing: schedule,
                                      );
                                      break;
                                    case 'delete':
                                      _confirmDelete(schedule);
                                      break;
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: ListTile(
                                      leading: Icon(Icons.edit),
                                      title: Text('Edit'),
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: ListTile(
                                      leading: Icon(Icons.delete, color: Colors.red),
                                      title: Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                setState(() {
                                  _selectedSchedule = isSelected ? null : schedule;
                                });
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(
          message: 'Failed to load timetable',
          details: error.toString(),
          onRetry: () => ref.invalidate(timetableProvider(timetableFilters)),
        ),
      ),
    );
  }

  Map<String, List<Schedule>> _groupSchedules(List<dynamic> raw) {
    final grouped = <String, List<Schedule>>{};
    for (final entry in raw) {
      final schedule = Schedule.fromJson(Map<String, dynamic>.from(entry as Map));
      grouped.putIfAbsent(schedule.dayOfWeek, () => []).add(schedule);
    }
    for (final day in grouped.keys) {
      grouped[day]!.sort((a, b) => a.period.compareTo(b.period));
    }
    return grouped;
  }

  Future<void> _openPeriodSheet({
    required String sectionId,
    required String dayOfWeek,
    required List<Subject> subjects,
    Schedule? existing,
  }) async {
    if (!mounted) return;

    if (subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add subjects for this department/year first.')),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: _PeriodFormSheet(
            sectionId: sectionId,
            dayOfWeek: dayOfWeek,
            subjects: subjects,
            existing: existing,
            onSaved: () {
              Navigator.of(sheetContext).pop();
              ref.invalidate(timetableProvider(TimetableFilters(sectionId: sectionId)));
            },
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(Schedule schedule) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Period'),
        content: Text('Remove ${schedule.subjectName} at ${schedule.startTime}?'),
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

    try {
      await ref.read(scheduleRepositoryProvider).deleteSchedule(schedule.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ${schedule.subjectName}')),
      );
      ref.invalidate(timetableProvider(TimetableFilters(sectionId: widget.sectionId)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete period: $error')),
      );
    }
  }
}

class _EmptyTimetableMessage extends StatelessWidget {
  const _EmptyTimetableMessage({required this.day});

  final String day;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_outlined, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No periods scheduled for $day',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap “Add Period” to create a timetable entry.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
            ElevatedButton.icon(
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

class _PeriodFormSheet extends ConsumerStatefulWidget {
  const _PeriodFormSheet({
    required this.sectionId,
    required this.dayOfWeek,
    required this.subjects,
    required this.onSaved,
    this.existing,
  });

  final String sectionId;
  final String dayOfWeek;
  final List<Subject> subjects;
  final Schedule? existing;
  final VoidCallback onSaved;

  @override
  ConsumerState<_PeriodFormSheet> createState() => _PeriodFormSheetState();
}

class _PeriodFormSheetState extends ConsumerState<_PeriodFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String? _subjectId;
  late int _period;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late String _room;
  late String _type;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _subjectId = existing?.subjectId;
    _period = existing?.period ?? 1;
    _startTime = _parseTime(existing?.startTime ?? '09:00');
    _endTime = _parseTime(existing?.endTime ?? '09:50');
    _room = existing?.room ?? '';
    _type = existing?.type ?? 'theory';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppConstants.defaultPadding,
          right: AppConstants.defaultPadding,
          top: AppConstants.defaultPadding,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppConstants.defaultPadding,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(widget.existing == null ? Icons.add : Icons.edit),
                  const SizedBox(width: 12),
                  Text(
                    widget.existing == null ? 'Add Period' : 'Edit Period',
                    style: theme.textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _subjectId,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  prefixIcon: Icon(Icons.menu_book_outlined),
                ),
                isExpanded: true,
                items: widget.subjects
                    .map(
                      (subject) => DropdownMenuItem(
                        value: subject.id,
                        child: Text('${subject.code} • ${subject.name}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _subjectId = value),
                validator: (value) => value == null ? 'Select a subject' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _period.toString(),
                decoration: const InputDecoration(
                  labelText: 'Period number',
                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final parsed = int.tryParse(value ?? '');
                  if (parsed == null || parsed < 1 || parsed > 12) {
                    return 'Enter a number between 1 and 12';
                  }
                  return null;
                },
                onSaved: (value) => _period = int.parse(value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _TimePickerTile(
                      label: 'Start time',
                      time: _startTime,
                      onChanged: (value) => setState(() => _startTime = value),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePickerTile(
                      label: 'End time',
                      time: _endTime,
                      onChanged: (value) => setState(() => _endTime = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _room,
                decoration: const InputDecoration(
                  labelText: 'Room',
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter the room' : null,
                onSaved: (value) => _room = value!.trim(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'theory', child: Text('Theory')),
                  DropdownMenuItem(value: 'practical', child: Text('Practical')),
                  DropdownMenuItem(value: 'lab', child: Text('Lab')),
                ],
                onChanged: (value) => setState(() => _type = value ?? 'theory'),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_saving ? 'Saving...' : 'Save Period'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_endTime.hour < _startTime.hour ||
        (_endTime.hour == _startTime.hour && _endTime.minute <= _startTime.minute)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time.')),
      );
      return;
    }

    _formKey.currentState!.save();

    final payload = {
      'section_id': widget.sectionId,
      'subject_id': _subjectId,
      'day_of_week': widget.dayOfWeek,
      'period': _period,
      'start_time': _formatTime(_startTime),
      'end_time': _formatTime(_endTime),
      'room': _room,
      'type': _type,
    };

    setState(() => _saving = true);

    try {
      final repository = ref.read(scheduleRepositoryProvider);
      if (widget.existing == null) {
        await repository.createSchedule(payload);
      } else {
        await repository.updateSchedule(widget.existing!.id, payload);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.existing == null ? 'Period added' : 'Period updated'),
        ),
      );
      widget.onSaved();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save period: $error')),
      );
      setState(() => _saving = false);
    }
  }

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return const TimeOfDay(hour: 9, minute: 0);
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = int.tryParse(parts[1]) ?? 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _TimePickerTile extends StatelessWidget {
  const _TimePickerTile({
    required this.label,
    required this.time,
    required this.onChanged,
  });

  final String label;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(time.format(context)),
      trailing: const Icon(Icons.schedule_outlined),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
    );
  }
}
