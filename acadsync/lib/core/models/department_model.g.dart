// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'department_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Department _$DepartmentFromJson(Map<String, dynamic> json) => $checkedCreate(
      'Department',
      json,
      ($checkedConvert) {
        final val = Department(
          id: $checkedConvert('id', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          code: $checkedConvert('code', (v) => v as String?),
          description: $checkedConvert('description', (v) => v as String?),
          hodId: $checkedConvert('hod_id', (v) => v as String?),
          hodName: $checkedConvert('hod_name', (v) => v as String?),
          totalSections: $checkedConvert(
              'total_sections', (v) => (v as num?)?.toInt() ?? 0),
          totalStudents: $checkedConvert(
              'total_students', (v) => (v as num?)?.toInt() ?? 0),
          totalTeachers: $checkedConvert(
              'total_teachers', (v) => (v as num?)?.toInt() ?? 0),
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
        'hodId': 'hod_id',
        'hodName': 'hod_name',
        'totalSections': 'total_sections',
        'totalStudents': 'total_students',
        'totalTeachers': 'total_teachers',
        'isActive': 'is_active',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at',
        'isDeleted': 'is_deleted'
      },
    );

Map<String, dynamic> _$DepartmentToJson(Department instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'description': instance.description,
      'hod_id': instance.hodId,
      'hod_name': instance.hodName,
      'total_sections': instance.totalSections,
      'total_students': instance.totalStudents,
      'total_teachers': instance.totalTeachers,
      'is_active': instance.isActive,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'is_deleted': instance.isDeleted,
    };
