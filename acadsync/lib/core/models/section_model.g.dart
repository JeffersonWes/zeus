// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Section _$SectionFromJson(Map<String, dynamic> json) => Section(
      id: json['id'] as String,
      name: json['name'] as String,
      departmentId: json['departmentId'] as String,
      departmentName: json['departmentName'] as String,
      year: json['year'] as String,
      semester: json['semester'] as String,
      tutorId: json['tutorId'] as String?,
      tutorName: json['tutorName'] as String?,
      totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
      maxCapacity: (json['maxCapacity'] as num?)?.toInt() ?? 60,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$SectionToJson(Section instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'departmentId': instance.departmentId,
      'departmentName': instance.departmentName,
      'year': instance.year,
      'semester': instance.semester,
      'tutorId': instance.tutorId,
      'tutorName': instance.tutorName,
      'totalStudents': instance.totalStudents,
      'maxCapacity': instance.maxCapacity,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
