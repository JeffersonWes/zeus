// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Schedule _$ScheduleFromJson(Map<String, dynamic> json) => Schedule(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      sectionName: json['sectionName'] as String,
      subjectId: json['subjectId'] as String,
      subjectName: json['subjectName'] as String,
      subjectCode: json['subjectCode'] as String,
      teacherId: json['teacherId'] as String,
      teacherName: json['teacherName'] as String,
      dayOrder: json['dayOrder'] as String,
      dayOfWeek: json['dayOfWeek'] as String,
      period: (json['period'] as num).toInt(),
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      room: json['room'] as String,
      type: json['type'] as String,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ScheduleToJson(Schedule instance) => <String, dynamic>{
      'id': instance.id,
      'sectionId': instance.sectionId,
      'sectionName': instance.sectionName,
      'subjectId': instance.subjectId,
      'subjectName': instance.subjectName,
      'subjectCode': instance.subjectCode,
      'teacherId': instance.teacherId,
      'teacherName': instance.teacherName,
      'dayOrder': instance.dayOrder,
      'dayOfWeek': instance.dayOfWeek,
      'period': instance.period,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'room': instance.room,
      'type': instance.type,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
