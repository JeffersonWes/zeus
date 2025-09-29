// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Section _$SectionFromJson(Map<String, dynamic> json) => $checkedCreate(
      'Section',
      json,
      ($checkedConvert) {
        final val = Section(
          id: $checkedConvert('id', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          departmentId: $checkedConvert('department_id', (v) => v as String),
          departmentName:
              $checkedConvert('department_name', (v) => v as String?),
          year: $checkedConvert('year', (v) => (v as num).toInt()),
          semester: $checkedConvert('semester', (v) => v as String?),
          tutorId: $checkedConvert('tutor_id', (v) => v as String?),
          tutorName: $checkedConvert('tutor_name', (v) => v as String?),
          totalStudents: $checkedConvert(
              'total_students', (v) => (v as num?)?.toInt() ?? 0),
          maxCapacity: $checkedConvert(
              'max_capacity', (v) => (v as num?)?.toInt() ?? 60),
          isActive: $checkedConvert('is_active', (v) => v as bool? ?? true),
          createdAt: $checkedConvert('created_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          isDeleted: $checkedConvert('is_deleted', (v) => v as bool? ?? false),
        );
        return val;
      },
      fieldKeyMap: const {
        'departmentId': 'department_id',
        'departmentName': 'department_name',
        'tutorId': 'tutor_id',
        'tutorName': 'tutor_name',
        'totalStudents': 'total_students',
        'maxCapacity': 'max_capacity',
        'isActive': 'is_active',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at',
        'isDeleted': 'is_deleted'
      },
    );

Map<String, dynamic> _$SectionToJson(Section instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'department_id': instance.departmentId,
      'department_name': instance.departmentName,
      'year': instance.year,
      'semester': instance.semester,
      'tutor_id': instance.tutorId,
      'tutor_name': instance.tutorName,
      'total_students': instance.totalStudents,
      'max_capacity': instance.maxCapacity,
      'is_active': instance.isActive,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'is_deleted': instance.isDeleted,
    };
