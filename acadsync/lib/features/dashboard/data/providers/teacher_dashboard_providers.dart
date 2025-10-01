import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/request_model.dart';
import '../../../../core/models/schedule_model.dart';
import '../../../../core/models/substitution_model.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../files/data/providers/file_providers.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';
import '../../../workflow/presentation/providers/workflow_providers.dart';

/// API service provider for schedule endpoints specific to teacher dashboards.
/// Provider for fetching today's classes for the logged-in teacher.
final teacherTodayClassesProvider = FutureProvider<List<Schedule>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final teacherId = user?.id;
  if (teacherId == null) return [];

  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getTodaySchedule(teacherId: teacherId);
});

/// Provider for fetching classes assigned to the teacher grouped by section.
final teacherWeeklyScheduleProvider =
    FutureProvider<Map<String, List<Schedule>>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final teacherId = user?.id;
  if (teacherId == null) return {};

  final repository = ref.watch(scheduleRepositoryProvider);
  return repository.getWeekSchedule(teacherId: teacherId);
});

/// Provider for retrieving substitutions involving the teacher.
final teacherMySubstitutionsProvider = FutureProvider<List<Substitution>>((ref) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getMySubstitutions(type: 'assigned');
});

/// Provider for retrieving pending requests requiring teacher approval.
final teacherPendingApprovalsProvider = FutureProvider<List<Request>>((ref) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getPendingApprovalRequests(type: null);
});

/// Aggregated statistics for teacher dashboards.
class TeacherDashboardStats {
  final int classesToday;
  final int totalStudents;
  final int pendingRequests;
  final int sharedFiles;

  const TeacherDashboardStats({
    required this.classesToday,
    required this.totalStudents,
    required this.pendingRequests,
    required this.sharedFiles,
  });
}

/// Provider that computes high-level dashboard metrics for teachers.
final teacherDashboardStatsProvider = FutureProvider<TeacherDashboardStats>((ref) async {
  final user = ref.watch(currentUserProvider);
  final teacherId = user?.id;
  final sectionId = user?.profile?.tutorSection;

  final todayClasses = await ref.watch(teacherTodayClassesProvider.future);
  final pendingRequests = await ref.watch(teacherPendingApprovalsProvider.future);

  // Count files shared/uploaded by the teacher using existing repository
  final fileRepository = ref.watch(fileRepositoryProvider);
  final files = await fileRepository.getMyFiles();

  int totalStudents = 0;
  if (sectionId != null) {
    final students = await ref.watch(sectionStudentsProvider(sectionId).future);
    totalStudents = students.length;
  }

  return TeacherDashboardStats(
    classesToday: teacherId == null ? 0 : todayClasses.length,
    totalStudents: totalStudents,
    pendingRequests: pendingRequests.length,
    sharedFiles: files.length,
  );
});
