import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/schedule_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/schedule_card.dart';

class StudentScheduleScreen extends ConsumerStatefulWidget {
  const StudentScheduleScreen({super.key});

  @override
  ConsumerState<StudentScheduleScreen> createState() => _StudentScheduleScreenState();
}

class _StudentScheduleScreenState extends ConsumerState<StudentScheduleScreen> {
  String? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _currentWeekday();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final sectionId = user?.profile?.sectionId;

    if (sectionId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Schedule')),
        body: const Center(child: Text('Section information not available.')),
      );
    }

    final scheduleProvider = weekScheduleProvider(
      WeekScheduleFilters(sectionId: sectionId),
    );

    final scheduleAsync = ref.watch(scheduleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(scheduleProvider);
            },
          ),
        ],
      ),
      body: scheduleAsync.when(
        data: (scheduleMap) {
          if (scheduleMap.isEmpty) {
            return _buildEmptyState(theme);
          }

          final orderedDays = _orderedDays(scheduleMap.keys.toList());
          _selectedDay ??= orderedDays.first;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: orderedDays.contains(_selectedDay) ? _selectedDay : orderedDays.first,
                        decoration: const InputDecoration(
                          labelText: 'Day of Week',
                          border: OutlineInputBorder(),
                        ),
                        items: orderedDays
                            .map((day) => DropdownMenuItem(
                                  value: day,
                                  child: Text(day),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDay = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.invalidate(scheduleProvider);
                      },
                      icon: const Icon(Icons.sync),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(scheduleProvider);
                    await ref.read(scheduleProvider.future);
                  },
                  child: _buildScheduleList(
                    theme,
                    scheduleMap,
                    orderedDays,
                    _selectedDay ?? orderedDays.first,
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorState(error.toString(), scheduleProvider),
      ),
    );
  }

  Widget _buildScheduleList(
    ThemeData theme,
    Map<String, List<Schedule>> scheduleMap,
    List<String> orderedDays,
    String selectedDay,
  ) {
    final daySchedules = scheduleMap[selectedDay] ?? [];

    if (daySchedules.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.free_breakfast, size: 48, color: Colors.orange),
                SizedBox(height: 12),
                Text('No classes scheduled for this day'),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: daySchedules.length,
      itemBuilder: (context, index) {
        final schedule = daySchedules[index];
        final isCurrent = _isCurrentPeriod(schedule);

        return ScheduleCard(
          time: '${schedule.startTime} - ${schedule.endTime}',
          subject: '${schedule.subjectName} (${schedule.subjectCode})',
          teacher: schedule.teacherName,
          room: schedule.room,
          isActive: isCurrent,
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'No schedule available',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Your weekly timetable will appear here once published.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    String message,
    FutureProvider<Map<String, List<Schedule>>> scheduleProvider,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(scheduleProvider);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  List<String> _orderedDays(List<String> availableDays) {
    const dayOrder = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final normalized = availableDays.map(_normalizeDay).toSet();

    return dayOrder.where((day) => normalized.contains(day)).toList();
  }

  String _normalizeDay(String value) {
    final lower = value.toLowerCase();
    for (final day in AppConstants.daysOfWeek) {
      if (day.toLowerCase() == lower) {
        return day;
      }
    }

    // Try parsing from ISO date string (e.g., 2024-05-01)
    try {
      final parsed = DateTime.parse(value);
      return DateFormat('EEEE').format(parsed);
    } catch (_) {
      return value;
    }
  }

  bool _isCurrentPeriod(Schedule schedule) {
    try {
      final now = DateTime.now();
      final startParts = schedule.startTime.split(':');
      final endParts = schedule.endTime.split(':');

      if (startParts.length < 2 || endParts.length < 2) {
        return false;
      }

      final start = DateTime(now.year, now.month, now.day,
          int.parse(startParts[0]), int.parse(startParts[1]));
      final end = DateTime(now.year, now.month, now.day,
          int.parse(endParts[0]), int.parse(endParts[1]));

      return now.isAfter(start) && now.isBefore(end);
    } catch (_) {
      return false;
    }
  }

  String _currentWeekday() {
    final formatter = DateFormat('EEEE');
    return formatter.format(DateTime.now());
  }
}
