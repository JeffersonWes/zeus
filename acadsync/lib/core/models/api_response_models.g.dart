// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_response_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MapResponse _$MapResponseFromJson(Map<String, dynamic> json) => $checkedCreate(
      'MapResponse',
      json,
      ($checkedConvert) {
        final val = MapResponse(
          data: $checkedConvert('data', (v) => v as Map<String, dynamic>),
        );
        return val;
      },
    );

Map<String, dynamic> _$MapResponseToJson(MapResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

ListMapResponse _$ListMapResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ListMapResponse',
      json,
      ($checkedConvert) {
        final val = ListMapResponse(
          data: $checkedConvert(
              'data',
              (v) => (v as List<dynamic>)
                  .map((e) => e as Map<String, dynamic>)
                  .toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$ListMapResponseToJson(ListMapResponse instance) =>
    <String, dynamic>{
      'data': instance.data,
    };

StatsResponse _$StatsResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'StatsResponse',
      json,
      ($checkedConvert) {
        final val = StatsResponse(
          stats: $checkedConvert('stats', (v) => v as Map<String, dynamic>),
        );
        return val;
      },
    );

Map<String, dynamic> _$StatsResponseToJson(StatsResponse instance) =>
    <String, dynamic>{
      'stats': instance.stats,
    };

BulkOperationResponse _$BulkOperationResponseFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'BulkOperationResponse',
      json,
      ($checkedConvert) {
        final val = BulkOperationResponse(
          successCount:
              $checkedConvert('success_count', (v) => (v as num?)?.toInt()),
          failureCount:
              $checkedConvert('failure_count', (v) => (v as num?)?.toInt()),
          successIds: $checkedConvert('success_ids',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          failedIds: $checkedConvert('failed_ids',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          message: $checkedConvert('message', (v) => v as String?),
          details:
              $checkedConvert('details', (v) => v as Map<String, dynamic>?),
        );
        return val;
      },
      fieldKeyMap: const {
        'successCount': 'success_count',
        'failureCount': 'failure_count',
        'successIds': 'success_ids',
        'failedIds': 'failed_ids'
      },
    );

Map<String, dynamic> _$BulkOperationResponseToJson(
        BulkOperationResponse instance) =>
    <String, dynamic>{
      'success_count': instance.successCount,
      'failure_count': instance.failureCount,
      'success_ids': instance.successIds,
      'failed_ids': instance.failedIds,
      'message': instance.message,
      'details': instance.details,
    };

UploadUrlResponse _$UploadUrlResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'UploadUrlResponse',
      json,
      ($checkedConvert) {
        final val = UploadUrlResponse(
          uploadUrl: $checkedConvert('upload_url', (v) => v as String),
          fileKey: $checkedConvert('file_key', (v) => v as String),
          metadata:
              $checkedConvert('metadata', (v) => v as Map<String, dynamic>?),
        );
        return val;
      },
      fieldKeyMap: const {'uploadUrl': 'upload_url', 'fileKey': 'file_key'},
    );

Map<String, dynamic> _$UploadUrlResponseToJson(UploadUrlResponse instance) =>
    <String, dynamic>{
      'upload_url': instance.uploadUrl,
      'file_key': instance.fileKey,
      'metadata': instance.metadata,
    };

NotificationSettingsResponse _$NotificationSettingsResponseFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'NotificationSettingsResponse',
      json,
      ($checkedConvert) {
        final val = NotificationSettingsResponse(
          emailEnabled: $checkedConvert('email_enabled', (v) => v as bool),
          pushEnabled: $checkedConvert('push_enabled', (v) => v as bool),
          smsEnabled: $checkedConvert('sms_enabled', (v) => v as bool),
          preferences: $checkedConvert(
              'preferences',
              (v) => (v as Map<String, dynamic>?)?.map(
                    (k, e) => MapEntry(k, e as bool),
                  )),
          additionalSettings: $checkedConvert(
              'additional_settings', (v) => v as Map<String, dynamic>?),
        );
        return val;
      },
      fieldKeyMap: const {
        'emailEnabled': 'email_enabled',
        'pushEnabled': 'push_enabled',
        'smsEnabled': 'sms_enabled',
        'additionalSettings': 'additional_settings'
      },
    );

Map<String, dynamic> _$NotificationSettingsResponseToJson(
        NotificationSettingsResponse instance) =>
    <String, dynamic>{
      'email_enabled': instance.emailEnabled,
      'push_enabled': instance.pushEnabled,
      'sms_enabled': instance.smsEnabled,
      'preferences': instance.preferences,
      'additional_settings': instance.additionalSettings,
    };

DayOrderResponse _$DayOrderResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'DayOrderResponse',
      json,
      ($checkedConvert) {
        final val = DayOrderResponse(
          currentDay: $checkedConvert('current_day', (v) => (v as num).toInt()),
          date: $checkedConvert(
              'date', (v) => v == null ? null : DateTime.parse(v as String)),
          description: $checkedConvert('description', (v) => v as String?),
          metadata:
              $checkedConvert('metadata', (v) => v as Map<String, dynamic>?),
        );
        return val;
      },
      fieldKeyMap: const {'currentDay': 'current_day'},
    );

Map<String, dynamic> _$DayOrderResponseToJson(DayOrderResponse instance) =>
    <String, dynamic>{
      'current_day': instance.currentDay,
      'date': instance.date?.toIso8601String(),
      'description': instance.description,
      'metadata': instance.metadata,
    };

TimetableResponse _$TimetableResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'TimetableResponse',
      json,
      ($checkedConvert) {
        final val = TimetableResponse(
          sectionId: $checkedConvert('section_id', (v) => v as String?),
          teacherId: $checkedConvert('teacher_id', (v) => v as String?),
          schedule: $checkedConvert(
              'schedule',
              (v) => (v as List<dynamic>)
                  .map((e) => e as Map<String, dynamic>)
                  .toList()),
          scheduleByDay: $checkedConvert(
              'schedule_by_day',
              (v) => (v as Map<String, dynamic>).map(
                    (k, e) => MapEntry(
                        k,
                        (e as List<dynamic>)
                            .map((e) => e as Map<String, dynamic>)
                            .toList()),
                  )),
          metadata:
              $checkedConvert('metadata', (v) => v as Map<String, dynamic>?),
        );
        return val;
      },
      fieldKeyMap: const {
        'sectionId': 'section_id',
        'teacherId': 'teacher_id',
        'scheduleByDay': 'schedule_by_day'
      },
    );

Map<String, dynamic> _$TimetableResponseToJson(TimetableResponse instance) =>
    <String, dynamic>{
      'section_id': instance.sectionId,
      'teacher_id': instance.teacherId,
      'schedule': instance.schedule,
      'schedule_by_day': instance.scheduleByDay,
      'metadata': instance.metadata,
    };

BulkScheduleRequest _$BulkScheduleRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'BulkScheduleRequest',
      json,
      ($checkedConvert) {
        final val = BulkScheduleRequest(
          schedules: $checkedConvert(
              'schedules',
              (v) => (v as List<dynamic>)
                  .map((e) => e as Map<String, dynamic>)
                  .toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$BulkScheduleRequestToJson(
        BulkScheduleRequest instance) =>
    <String, dynamic>{
      'schedules': instance.schedules,
    };

FileListResponse _$FileListResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'FileListResponse',
      json,
      ($checkedConvert) {
        final val = FileListResponse(
          files: $checkedConvert(
              'files',
              (v) => (v as List<dynamic>)
                  .map((e) => FileModel.fromJson(e as Map<String, dynamic>))
                  .toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$FileListResponseToJson(FileListResponse instance) =>
    <String, dynamic>{
      'files': instance.files.map((e) => e.toJson()).toList(),
    };
