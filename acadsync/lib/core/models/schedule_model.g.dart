// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Schedule _$ScheduleFromJson(Map<String, dynamic> json) => $checkedCreate(
      'Schedule',
      json,
      ($checkedConvert) {
        final val = Schedule(
          id: $checkedConvert('id', (v) => v as String),
          sectionId: $checkedConvert('section_id', (v) => v as String),
          sectionName: $checkedConvert('section_name', (v) => v as String),
          subjectId: $checkedConvert('subject_id', (v) => v as String),
          subjectName: $checkedConvert('subject_name', (v) => v as String),
          subjectCode: $checkedConvert('subject_code', (v) => v as String),
          teacherId: $checkedConvert('teacher_id', (v) => v as String),
          teacherName: $checkedConvert('teacher_name', (v) => v as String),
          dayOrder: $checkedConvert('day_order', (v) => v as String),
          dayOfWeek: $checkedConvert('day_of_week', (v) => v as String),
          period: $checkedConvert('period', (v) => (v as num).toInt()),
          startTime: $checkedConvert('start_time', (v) => v as String),
          endTime: $checkedConvert('end_time', (v) => v as String),
          room: $checkedConvert('room', (v) => v as String),
          type: $checkedConvert('type', (v) => v as String),
          isActive: $checkedConvert('is_active', (v) => v as bool? ?? true),
          createdAt: $checkedConvert('created_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'sectionId': 'section_id',
        'sectionName': 'section_name',
        'subjectId': 'subject_id',
        'subjectName': 'subject_name',
        'subjectCode': 'subject_code',
        'teacherId': 'teacher_id',
        'teacherName': 'teacher_name',
        'dayOrder': 'day_order',
        'dayOfWeek': 'day_of_week',
        'startTime': 'start_time',
        'endTime': 'end_time',
        'isActive': 'is_active',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at'
      },
    );

Map<String, dynamic> _$ScheduleToJson(Schedule instance) => <String, dynamic>{
      'id': instance.id,
      'section_id': instance.sectionId,
      'section_name': instance.sectionName,
      'subject_id': instance.subjectId,
      'subject_name': instance.subjectName,
      'subject_code': instance.subjectCode,
      'teacher_id': instance.teacherId,
      'teacher_name': instance.teacherName,
      'day_order': instance.dayOrder,
      'day_of_week': instance.dayOfWeek,
      'period': instance.period,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'room': instance.room,
      'type': instance.type,
      'is_active': instance.isActive,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
