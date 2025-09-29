// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'substitution_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Substitution _$SubstitutionFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'Substitution',
      json,
      ($checkedConvert) {
        final val = Substitution(
          id: $checkedConvert('id', (v) => v as String),
          originalTeacherId:
              $checkedConvert('original_teacher_id', (v) => v as String),
          originalTeacherName:
              $checkedConvert('original_teacher_name', (v) => v as String),
          substituteTeacherId:
              $checkedConvert('substitute_teacher_id', (v) => v as String),
          substituteTeacherName:
              $checkedConvert('substitute_teacher_name', (v) => v as String),
          sectionId: $checkedConvert('section_id', (v) => v as String),
          sectionName: $checkedConvert('section_name', (v) => v as String),
          subjectId: $checkedConvert('subject_id', (v) => v as String),
          subjectName: $checkedConvert('subject_name', (v) => v as String),
          subjectCode: $checkedConvert('subject_code', (v) => v as String),
          date: $checkedConvert('date', (v) => DateTime.parse(v as String)),
          period: $checkedConvert('period', (v) => (v as num).toInt()),
          startTime: $checkedConvert('start_time', (v) => v as String),
          endTime: $checkedConvert('end_time', (v) => v as String),
          room: $checkedConvert('room', (v) => v as String),
          reason: $checkedConvert('reason', (v) => v as String),
          status: $checkedConvert('status', (v) => v as String),
          notes: $checkedConvert('notes', (v) => v as String?),
          createdById: $checkedConvert('created_by_id', (v) => v as String),
          createdByName: $checkedConvert('created_by_name', (v) => v as String),
          createdAt:
              $checkedConvert('created_at', (v) => DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'originalTeacherId': 'original_teacher_id',
        'originalTeacherName': 'original_teacher_name',
        'substituteTeacherId': 'substitute_teacher_id',
        'substituteTeacherName': 'substitute_teacher_name',
        'sectionId': 'section_id',
        'sectionName': 'section_name',
        'subjectId': 'subject_id',
        'subjectName': 'subject_name',
        'subjectCode': 'subject_code',
        'startTime': 'start_time',
        'endTime': 'end_time',
        'createdById': 'created_by_id',
        'createdByName': 'created_by_name',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at'
      },
    );

Map<String, dynamic> _$SubstitutionToJson(Substitution instance) =>
    <String, dynamic>{
      'id': instance.id,
      'original_teacher_id': instance.originalTeacherId,
      'original_teacher_name': instance.originalTeacherName,
      'substitute_teacher_id': instance.substituteTeacherId,
      'substitute_teacher_name': instance.substituteTeacherName,
      'section_id': instance.sectionId,
      'section_name': instance.sectionName,
      'subject_id': instance.subjectId,
      'subject_name': instance.subjectName,
      'subject_code': instance.subjectCode,
      'date': instance.date.toIso8601String(),
      'period': instance.period,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'room': instance.room,
      'reason': instance.reason,
      'status': instance.status,
      'notes': instance.notes,
      'created_by_id': instance.createdById,
      'created_by_name': instance.createdByName,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
