// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Subject _$SubjectFromJson(Map<String, dynamic> json) => $checkedCreate(
      'Subject',
      json,
      ($checkedConvert) {
        final val = Subject(
          id: $checkedConvert('id', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          code: $checkedConvert('code', (v) => v as String),
          departmentId: $checkedConvert('department_id', (v) => v as String),
          departmentName:
              $checkedConvert('department_name', (v) => v as String?),
          year: $checkedConvert('year', (v) => v as String),
          semester: $checkedConvert('semester', (v) => v as String),
          credits: $checkedConvert('credits', (v) => (v as num).toInt()),
          type: $checkedConvert('type', (v) => v as String),
          description: $checkedConvert('description', (v) => v as String?),
          isActive: $checkedConvert('is_active', (v) => v as bool? ?? true),
          createdAt: $checkedConvert('created_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'departmentId': 'department_id',
        'departmentName': 'department_name',
        'isActive': 'is_active',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at'
      },
    );

Map<String, dynamic> _$SubjectToJson(Subject instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'department_id': instance.departmentId,
      'department_name': instance.departmentName,
      'year': instance.year,
      'semester': instance.semester,
      'credits': instance.credits,
      'type': instance.type,
      'description': instance.description,
      'is_active': instance.isActive,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
