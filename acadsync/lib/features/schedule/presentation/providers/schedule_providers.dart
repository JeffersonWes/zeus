import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/models/schedule_model.dart';
import '../../data/datasources/schedule_api_service.dart';
import '../../data/repositories/schedule_repository.dart';

// API Service Provider
final scheduleApiServiceProvider = Provider<ScheduleApiService>((ref) {
  return ScheduleApiService(DioClient.instance);
});

// Repository Provider
final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  final apiService = ref.watch(scheduleApiServiceProvider);
  return ScheduleRepository(apiService);
});

// Schedule Providers
final schedulesProvider = FutureProvider.family<List<Schedule>, ScheduleFilters>((ref, filters) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getSchedules(
    sectionId: filters.sectionId,
    teacherId: filters.teacherId,
    dayOrder: filters.dayOrder,
    dayOfWeek: filters.dayOfWeek,
    date: filters.date,
  );
});

final todayScheduleProvider = FutureProvider.family<List<Schedule>, TodayScheduleFilters>((ref, filters) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getTodaySchedule(
    sectionId: filters.sectionId,
    teacherId: filters.teacherId,
  );
});

final weekScheduleProvider = FutureProvider.family<Map<String, List<Schedule>>, WeekScheduleFilters>((ref, filters) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getWeekSchedule(
    sectionId: filters.sectionId,
    teacherId: filters.teacherId,
    startDate: filters.startDate,
  );
});

final scheduleByIdProvider = FutureProvider.family<Schedule, String>((ref, scheduleId) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getScheduleById(scheduleId);
});

// Timetable Providers
final timetableProvider = FutureProvider.family<Map<String, dynamic>, TimetableFilters>((ref, filters) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getTimetable(
    sectionId: filters.sectionId,
    teacherId: filters.teacherId,
  );
});

// Day Order Providers
final currentDayOrderProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getCurrentDayOrder();
});

// Period Configuration Provider
final periodConfigurationProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getPeriodConfiguration();
});

// Filter Classes
class ScheduleFilters {
  final String? sectionId;
  final String? teacherId;
  final String? dayOrder;
  final String? dayOfWeek;
  final String? date;

  const ScheduleFilters({
    this.sectionId,
    this.teacherId,
    this.dayOrder,
    this.dayOfWeek,
    this.date,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduleFilters &&
          runtimeType == other.runtimeType &&
          sectionId == other.sectionId &&
          teacherId == other.teacherId &&
          dayOrder == other.dayOrder &&
          dayOfWeek == other.dayOfWeek &&
          date == other.date;

  @override
  int get hashCode =>
      sectionId.hashCode ^
      teacherId.hashCode ^
      dayOrder.hashCode ^
      dayOfWeek.hashCode ^
      date.hashCode;
}

class TodayScheduleFilters {
  final String? sectionId;
  final String? teacherId;

  const TodayScheduleFilters({
    this.sectionId,
    this.teacherId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodayScheduleFilters &&
          runtimeType == other.runtimeType &&
          sectionId == other.sectionId &&
          teacherId == other.teacherId;

  @override
  int get hashCode => sectionId.hashCode ^ teacherId.hashCode;
}

class WeekScheduleFilters {
  final String? sectionId;
  final String? teacherId;
  final String? startDate;

  const WeekScheduleFilters({
    this.sectionId,
    this.teacherId,
    this.startDate,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeekScheduleFilters &&
          runtimeType == other.runtimeType &&
          sectionId == other.sectionId &&
          teacherId == other.teacherId &&
          startDate == other.startDate;

  @override
  int get hashCode => sectionId.hashCode ^ teacherId.hashCode ^ startDate.hashCode;
}

class TimetableFilters {
  final String? sectionId;
  final String? teacherId;

  const TimetableFilters({
    this.sectionId,
    this.teacherId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimetableFilters &&
          runtimeType == other.runtimeType &&
          sectionId == other.sectionId &&
          teacherId == other.teacherId;

  @override
  int get hashCode => sectionId.hashCode ^ teacherId.hashCode;
}
