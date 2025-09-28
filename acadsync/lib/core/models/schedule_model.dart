import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'schedule_model.g.dart';

@JsonSerializable()
class Schedule extends Equatable {
  final String id;
  final String sectionId;
  final String sectionName;
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final String teacherId;
  final String teacherName;
  final String dayOrder; // 1, 2, 3, 4, 5 (for day rotation)
  final String dayOfWeek; // monday, tuesday, etc.
  final int period; // 1-8
  final String startTime; // "09:00"
  final String endTime; // "09:50"
  final String room;
  final String type; // theory, practical, lab
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Schedule({
    required this.id,
    required this.sectionId,
    required this.sectionName,
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.teacherId,
    required this.teacherName,
    required this.dayOrder,
    required this.dayOfWeek,
    required this.period,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.type,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => _$ScheduleFromJson(json);
  Map<String, dynamic> toJson() => _$ScheduleToJson(this);

  Schedule copyWith({
    String? id,
    String? sectionId,
    String? sectionName,
    String? subjectId,
    String? subjectName,
    String? subjectCode,
    String? teacherId,
    String? teacherName,
    String? dayOrder,
    String? dayOfWeek,
    int? period,
    String? startTime,
    String? endTime,
    String? room,
    String? type,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Schedule(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      subjectCode: subjectCode ?? this.subjectCode,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      dayOrder: dayOrder ?? this.dayOrder,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      period: period ?? this.period,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        sectionId,
        sectionName,
        subjectId,
        subjectName,
        subjectCode,
        teacherId,
        teacherName,
        dayOrder,
        dayOfWeek,
        period,
        startTime,
        endTime,
        room,
        type,
        isActive,
        createdAt,
        updatedAt,
      ];
}
