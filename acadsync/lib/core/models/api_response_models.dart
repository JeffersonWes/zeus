import 'package:json_annotation/json_annotation.dart';
import 'file_model.dart';

part 'api_response_models.g.dart';

/// Generic response wrapper for `Map<String, dynamic>` responses
@JsonSerializable()
class MapResponse {
  final Map<String, dynamic> data;

  MapResponse({required this.data});

  factory MapResponse.fromJson(Map<String, dynamic> json) {
    // Handle backend response format with 'success' and 'data' fields
    if (json.containsKey('data') && json.containsKey('success')) {
      return MapResponse(data: json['data'] as Map<String, dynamic>);
    }
    // Handle direct data response
    return MapResponse(data: json);
  }

  Map<String, dynamic> toJson() => data;
}

/// Generic response wrapper for `List<Map<String, dynamic>>` responses
@JsonSerializable()
class ListMapResponse {
  final List<Map<String, dynamic>> data;

  ListMapResponse({required this.data});

  /// Creates a `ListMapResponse` from various backend payload shapes.
  ///
  /// Accepted formats:
  /// - `{ "success": true, "data": [...] }`
  /// - `{ "data": [...] }`
  /// - a raw list `[...]`
  /// - a single map `{...}`
  factory ListMapResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      final dynamic payload = json.containsKey('data') ? json['data'] : json;

      if (payload is List) {
        return ListMapResponse(
          data: payload
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList(),
        );
      }

      if (payload is Map) {
        return ListMapResponse(
          data: [Map<String, dynamic>.from(payload)],
        );
      }

      return ListMapResponse(data: const []);
    }

    if (json is List) {
      return ListMapResponse(
        data: json
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList(),
      );
    }

    if (json is Map) {
      return ListMapResponse(
        data: [Map<String, dynamic>.from(json.cast<String, dynamic>())],
      );
    }

    return ListMapResponse(data: const []);
  }

  List<Map<String, dynamic>> toJson() => data;
}

/// Response wrapper for stats endpoints
@JsonSerializable()
class StatsResponse {
  final Map<String, dynamic> stats;

  StatsResponse({required this.stats});

  factory StatsResponse.fromJson(Map<String, dynamic> json) {
    // Handle backend response format with 'success' and 'data' fields
    if (json.containsKey('data') && json.containsKey('success')) {
      return StatsResponse(stats: json['data'] as Map<String, dynamic>);
    }
    // Handle direct data response
    return StatsResponse(stats: json);
  }

  Map<String, dynamic> toJson() => stats;
}

/// Response wrapper for bulk operation results
@JsonSerializable()
class BulkOperationResponse {
  final int? successCount;
  final int? failureCount;
  final List<String>? successIds;
  final List<String>? failedIds;
  final String? message;
  final Map<String, dynamic>? details;

  BulkOperationResponse({
    this.successCount,
    this.failureCount,
    this.successIds,
    this.failedIds,
    this.message,
    this.details,
  });

  factory BulkOperationResponse.fromJson(Map<String, dynamic> json) =>
      _$BulkOperationResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BulkOperationResponseToJson(this);
}

/// Response wrapper for file upload URL
@JsonSerializable()
class UploadUrlResponse {
  final String uploadUrl;
  final String fileKey;
  final Map<String, dynamic>? metadata;

  UploadUrlResponse({
    required this.uploadUrl,
    required this.fileKey,
    this.metadata,
  });

  factory UploadUrlResponse.fromJson(Map<String, dynamic> json) =>
      _$UploadUrlResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UploadUrlResponseToJson(this);
}

/// Response wrapper for notification settings
@JsonSerializable()
class NotificationSettingsResponse {
  final bool emailEnabled;
  final bool pushEnabled;
  final bool smsEnabled;
  final Map<String, bool>? preferences;
  final Map<String, dynamic>? additionalSettings;

  NotificationSettingsResponse({
    required this.emailEnabled,
    required this.pushEnabled,
    required this.smsEnabled,
    this.preferences,
    this.additionalSettings,
  });

  factory NotificationSettingsResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsResponseToJson(this);
}

/// Response wrapper for day order
@JsonSerializable()
class DayOrderResponse {
  final int currentDay;
  final DateTime? date;
  final String? description;
  final Map<String, dynamic>? metadata;

  DayOrderResponse({
    required this.currentDay,
    this.date,
    this.description,
    this.metadata,
  });

  factory DayOrderResponse.fromJson(Map<String, dynamic> json) =>
      _$DayOrderResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DayOrderResponseToJson(this);
}

/// Response wrapper for timetable
@JsonSerializable()
class TimetableResponse {
  final String? sectionId;
  final String? teacherId;
  final List<Map<String, dynamic>> schedule;
  final Map<String, List<Map<String, dynamic>>> scheduleByDay;
  final Map<String, dynamic>? metadata;

  TimetableResponse({
    this.sectionId,
    this.teacherId,
    required this.schedule,
    required this.scheduleByDay,
    this.metadata,
  });

  factory TimetableResponse.fromJson(Map<String, dynamic> json) {
    final rawSchedule = json['schedule'];
    List<Map<String, dynamic>> normalizedSchedule;
    final Map<String, List<Map<String, dynamic>>> groupedSchedule = {};

    if (rawSchedule is List) {
      normalizedSchedule = rawSchedule
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      for (final item in normalizedSchedule) {
        final day = (item['day_of_week'] ?? '').toString();
        if (day.isNotEmpty) {
          groupedSchedule.putIfAbsent(day, () => []).add(item);
        }
      }
    } else if (rawSchedule is Map<String, dynamic>) {
      normalizedSchedule = rawSchedule.entries
          .where((entry) => entry.value is Map || entry.value is List)
          .expand((entry) {
            final value = entry.value;
            if (value is List) {
              return value
                  .whereType<Map>()
                  .map((item) => Map<String, dynamic>.from(item)
                    ..addAll({'day_of_week': entry.key}));
            }
            if (value is Map) {
              return [Map<String, dynamic>.from(value)..addAll({'day_of_week': entry.key})];
            }
            return <Map<String, dynamic>>[];
          })
          .toList();
      for (final entry in rawSchedule.entries) {
        final list = entry.value;
        if (list is List) {
          groupedSchedule[entry.key] = list
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item)
                ..putIfAbsent('day_of_week', () => entry.key))
              .toList();
        } else if (list is Map) {
          groupedSchedule[entry.key] = [
            Map<String, dynamic>.from(list)
              ..putIfAbsent('day_of_week', () => entry.key),
          ];
        }
      }
    } else {
      normalizedSchedule = const [];
    }

    return TimetableResponse(
      sectionId: json['section_id'] as String?,
      teacherId: json['teacher_id'] as String?,
      schedule: normalizedSchedule,
      scheduleByDay: groupedSchedule,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  TimetableResponse copyWith({
    String? sectionId,
    String? teacherId,
    List<Map<String, dynamic>>? schedule,
    Map<String, List<Map<String, dynamic>>>? scheduleByDay,
    Map<String, dynamic>? metadata,
  }) {
    return TimetableResponse(
      sectionId: sectionId ?? this.sectionId,
      teacherId: teacherId ?? this.teacherId,
      schedule: schedule ?? this.schedule,
      scheduleByDay: scheduleByDay ?? this.scheduleByDay,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
        if (sectionId != null) 'section_id': sectionId,
        if (teacherId != null) 'teacher_id': teacherId,
        'schedule': schedule,
        if (scheduleByDay.isNotEmpty) 'schedule_by_day': scheduleByDay,
        if (metadata != null) 'metadata': metadata,
      };
}

/// Wrapper for bulk schedule updates
@JsonSerializable()
class BulkScheduleRequest {
  final List<Map<String, dynamic>> schedules;

  BulkScheduleRequest({required this.schedules});

  factory BulkScheduleRequest.fromJson(Map<String, dynamic> json) =>
      _$BulkScheduleRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BulkScheduleRequestToJson(this);
}

/// Response wrapper for file list endpoints
@JsonSerializable(genericArgumentFactories: true)
class FileListResponse {
  final List<FileModel> files;

  FileListResponse({required this.files});

  factory FileListResponse.fromJson(Map<String, dynamic> json) =>
      _$FileListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FileListResponseToJson(this);
}
