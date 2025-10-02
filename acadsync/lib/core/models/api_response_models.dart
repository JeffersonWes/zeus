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

  factory ListMapResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic> && json.containsKey('data') && json.containsKey('success')) {
      // Handle backend response format with 'success' and 'data' fields
      final data = json['data'];
      if (data is List) {
        return ListMapResponse(
          data: data.map((e) => e as Map<String, dynamic>).toList(),
        );
      } else if (data is Map<String, dynamic>) {
        return ListMapResponse(data: [data]);
      } else {
        return ListMapResponse(data: []);
      }
    } else if (json is List) {
      return ListMapResponse(
        data: json.map((e) => e as Map<String, dynamic>).toList(),
      );
    } else if (json is Map<String, dynamic>) {
      // Handle case where API returns a single object instead of array
      return ListMapResponse(data: [json]);
    } else {
      return ListMapResponse(data: []);
    }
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
  final Map<String, dynamic>? metadata;

  TimetableResponse({
    this.sectionId,
    this.teacherId,
    required this.schedule,
    this.metadata,
  });

  factory TimetableResponse.fromJson(Map<String, dynamic> json) =>
      _$TimetableResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TimetableResponseToJson(this);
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
