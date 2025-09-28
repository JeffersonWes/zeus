// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'substitution_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Substitution _$SubstitutionFromJson(Map<String, dynamic> json) => Substitution(
      id: json['id'] as String,
      originalTeacherId: json['originalTeacherId'] as String,
      originalTeacherName: json['originalTeacherName'] as String,
      substituteTeacherId: json['substituteTeacherId'] as String,
      substituteTeacherName: json['substituteTeacherName'] as String,
      sectionId: json['sectionId'] as String,
      sectionName: json['sectionName'] as String,
      subjectId: json['subjectId'] as String,
      subjectName: json['subjectName'] as String,
      subjectCode: json['subjectCode'] as String,
      date: DateTime.parse(json['date'] as String),
      period: (json['period'] as num).toInt(),
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      room: json['room'] as String,
      reason: json['reason'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdById: json['createdById'] as String,
      createdByName: json['createdByName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$SubstitutionToJson(Substitution instance) =>
    <String, dynamic>{
      'id': instance.id,
      'originalTeacherId': instance.originalTeacherId,
      'originalTeacherName': instance.originalTeacherName,
      'substituteTeacherId': instance.substituteTeacherId,
      'substituteTeacherName': instance.substituteTeacherName,
      'sectionId': instance.sectionId,
      'sectionName': instance.sectionName,
      'subjectId': instance.subjectId,
      'subjectName': instance.subjectName,
      'subjectCode': instance.subjectCode,
      'date': instance.date.toIso8601String(),
      'period': instance.period,
      'startTime': instance.startTime,
      'endTime': instance.endTime,
      'room': instance.room,
      'reason': instance.reason,
      'status': instance.status,
      'notes': instance.notes,
      'createdById': instance.createdById,
      'createdByName': instance.createdByName,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
