import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/models/substitution_model.dart';
import '../../../../core/models/request_model.dart';
import '../../data/datasources/workflow_api_service.dart';
import '../../data/repositories/workflow_repository.dart';

// API Service Provider
final workflowApiServiceProvider = Provider<WorkflowApiService>((ref) {
  return WorkflowApiService(DioClient.instance);
});

// Repository Provider
final workflowRepositoryProvider = Provider<WorkflowRepository>((ref) {
  final apiService = ref.watch(workflowApiServiceProvider);
  return WorkflowRepository(apiService);
});

// Substitution Providers
final substitutionsProvider = FutureProvider.family<List<Substitution>, SubstitutionFilters>((ref, filters) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getSubstitutions(
    teacherId: filters.teacherId,
    sectionId: filters.sectionId,
    date: filters.date,
    status: filters.status,
    page: filters.page,
    limit: filters.limit,
  );
});

final todaySubstitutionsProvider = FutureProvider.family<List<Substitution>, TodaySubstitutionFilters>((ref, filters) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getTodaySubstitutions(
    teacherId: filters.teacherId,
    sectionId: filters.sectionId,
  );
});

final mySubstitutionsProvider = FutureProvider.family<List<Substitution>, MySubstitutionFilters>((ref, filters) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getMySubstitutions(
    type: filters.type,
    status: filters.status,
  );
});

final substitutionByIdProvider = FutureProvider.family<Substitution, String>((ref, substitutionId) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getSubstitutionById(substitutionId);
});

// Request Providers
final allRequestsProvider = FutureProvider.family<List<Request>, RequestFilters>((ref, filters) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getAllRequests(
    type: filters.type,
    studentId: filters.studentId,
    sectionId: filters.sectionId,
    status: filters.status,
    page: filters.page,
    limit: filters.limit,
  );
});

final myRequestsProvider = FutureProvider.family<List<Request>, MyRequestFilters>((ref, filters) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getMyRequests(
    type: filters.type,
    status: filters.status,
  );
});

final pendingApprovalRequestsProvider = FutureProvider.family<List<Request>, String?>((ref, type) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getPendingApprovalRequests(type: type);
});

final requestByIdProvider = FutureProvider.family<Request, String>((ref, requestId) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getRequestById(requestId);
});

// Statistics Providers
final requestStatsProvider = FutureProvider.family<Map<String, dynamic>, StatsFilters>((ref, filters) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getRequestStats(
    type: filters.type,
    period: filters.period,
  );
});

final substitutionStatsProvider = FutureProvider.family<Map<String, dynamic>, String?>((ref, period) async {
  final repository = ref.watch(workflowRepositoryProvider);
  return repository.getSubstitutionStats(period: period);
});

// Filter Classes
class SubstitutionFilters {
  final String? teacherId;
  final String? sectionId;
  final String? date;
  final String? status;
  final int? page;
  final int? limit;

  const SubstitutionFilters({
    this.teacherId,
    this.sectionId,
    this.date,
    this.status,
    this.page,
    this.limit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubstitutionFilters &&
          runtimeType == other.runtimeType &&
          teacherId == other.teacherId &&
          sectionId == other.sectionId &&
          date == other.date &&
          status == other.status &&
          page == other.page &&
          limit == other.limit;

  @override
  int get hashCode =>
      teacherId.hashCode ^
      sectionId.hashCode ^
      date.hashCode ^
      status.hashCode ^
      page.hashCode ^
      limit.hashCode;
}

class TodaySubstitutionFilters {
  final String? teacherId;
  final String? sectionId;

  const TodaySubstitutionFilters({
    this.teacherId,
    this.sectionId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodaySubstitutionFilters &&
          runtimeType == other.runtimeType &&
          teacherId == other.teacherId &&
          sectionId == other.sectionId;

  @override
  int get hashCode => teacherId.hashCode ^ sectionId.hashCode;
}

class MySubstitutionFilters {
  final String? type;
  final String? status;

  const MySubstitutionFilters({
    this.type,
    this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MySubstitutionFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          status == other.status;

  @override
  int get hashCode => type.hashCode ^ status.hashCode;
}

class RequestFilters {
  final String? type;
  final String? studentId;
  final String? sectionId;
  final String? status;
  final int? page;
  final int? limit;

  const RequestFilters({
    this.type,
    this.studentId,
    this.sectionId,
    this.status,
    this.page,
    this.limit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RequestFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          studentId == other.studentId &&
          sectionId == other.sectionId &&
          status == other.status &&
          page == other.page &&
          limit == other.limit;

  @override
  int get hashCode =>
      type.hashCode ^
      studentId.hashCode ^
      sectionId.hashCode ^
      status.hashCode ^
      page.hashCode ^
      limit.hashCode;
}

class MyRequestFilters {
  final String? type;
  final String? status;

  const MyRequestFilters({
    this.type,
    this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyRequestFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          status == other.status;

  @override
  int get hashCode => type.hashCode ^ status.hashCode;
}

class StatsFilters {
  final String? type;
  final String? period;

  const StatsFilters({
    this.type,
    this.period,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatsFilters &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          period == other.period;

  @override
  int get hashCode => type.hashCode ^ period.hashCode;
}

// Substitution State Notifier
final substitutionNotifierProvider = StateNotifierProvider<SubstitutionNotifier, WorkflowState>((ref) {
  final repository = ref.watch(workflowRepositoryProvider);
  return SubstitutionNotifier(repository, ref);
});

class SubstitutionNotifier extends StateNotifier<WorkflowState> {
  final WorkflowRepository _repository;
  final Ref _ref;

  SubstitutionNotifier(this._repository, this._ref) : super(const WorkflowState());

  Future<void> createSubstitution({
    required DateTime date,
    required int period,
    required String sectionId,
    required String subjectId,
    String? substituteTeacherId,
    required String reason,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final substitutionData = {
        'date': date.toIso8601String(),
        'period': period,
        'section_id': sectionId,
        'subject_id': subjectId,
        if (substituteTeacherId != null) 'substitute_teacher_id': substituteTeacherId,
        'reason': reason,
      };
      
      await _repository.createSubstitution(substitutionData);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Substitution created successfully',
      );
      
      // Refresh substitutions list
      _ref.invalidate(substitutionsProvider);
      _ref.invalidate(mySubstitutionsProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      successMessage: null,
      error: null,
    );
  }
}

// Request State Notifier
final requestNotifierProvider = StateNotifierProvider<RequestNotifier, WorkflowState>((ref) {
  final repository = ref.watch(workflowRepositoryProvider);
  return RequestNotifier(repository, ref);
});

class RequestNotifier extends StateNotifier<WorkflowState> {
  final WorkflowRepository _repository;
  final Ref _ref;

  RequestNotifier(this._repository, this._ref) : super(const WorkflowState());

  Future<void> approveRequest({
    required String requestId,
    String? comments,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _repository.approveRequest(requestId, {'comments': comments ?? ''});
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Request approved successfully',
      );
      
      // Refresh requests
      _ref.invalidate(allRequestsProvider);
      _ref.invalidate(myRequestsProvider);
      _ref.invalidate(pendingApprovalRequestsProvider);
      _ref.invalidate(requestByIdProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> rejectRequest({
    required String requestId,
    required String reason,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _repository.rejectRequest(requestId, {'reason': reason});
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Request rejected',
      );
      
      // Refresh requests
      _ref.invalidate(allRequestsProvider);
      _ref.invalidate(myRequestsProvider);
      _ref.invalidate(pendingApprovalRequestsProvider);
      _ref.invalidate(requestByIdProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      successMessage: null,
      error: null,
    );
  }
}

// Workflow State
class WorkflowState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const WorkflowState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  WorkflowState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return WorkflowState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}
