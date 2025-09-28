import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'substitution_model.g.dart';

@JsonSerializable()
class Substitution extends Equatable {
  final String id;
  final String originalTeacherId;
  final String originalTeacherName;
  final String substituteTeacherId;
  final String substituteTeacherName;
  final String sectionId;
  final String sectionName;
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final DateTime date;
  final int period;
  final String startTime;
  final String endTime;
  final String room;
  final String reason;
  final String status; // pending, approved, rejected, completed
  final String? notes;
  final String createdById;
  final String createdByName;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Substitution({
    required this.id,
    required this.originalTeacherId,
    required this.originalTeacherName,
    required this.substituteTeacherId,
    required this.substituteTeacherName,
    required this.sectionId,
    required this.sectionName,
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.date,
    required this.period,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.reason,
    required this.status,
    this.notes,
    required this.createdById,
    required this.createdByName,
    required this.createdAt,
    this.updatedAt,
  });

  factory Substitution.fromJson(Map<String, dynamic> json) => _$SubstitutionFromJson(json);
  Map<String, dynamic> toJson() => _$SubstitutionToJson(this);

  Substitution copyWith({
    String? id,
    String? originalTeacherId,
    String? originalTeacherName,
    String? substituteTeacherId,
    String? substituteTeacherName,
    String? sectionId,
    String? sectionName,
    String? subjectId,
    String? subjectName,
    String? subjectCode,
    DateTime? date,
    int? period,
    String? startTime,
    String? endTime,
    String? room,
    String? reason,
    String? status,
    String? notes,
    String? createdById,
    String? createdByName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Substitution(
      id: id ?? this.id,
      originalTeacherId: originalTeacherId ?? this.originalTeacherId,
      originalTeacherName: originalTeacherName ?? this.originalTeacherName,
      substituteTeacherId: substituteTeacherId ?? this.substituteTeacherId,
      substituteTeacherName: substituteTeacherName ?? this.substituteTeacherName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      subjectCode: subjectCode ?? this.subjectCode,
      date: date ?? this.date,
      period: period ?? this.period,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdById: createdById ?? this.createdById,
      createdByName: createdByName ?? this.createdByName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCompleted => status == 'completed';

  @override
  List<Object?> get props => [
        id,
        originalTeacherId,
        originalTeacherName,
        substituteTeacherId,
        substituteTeacherName,
        sectionId,
        sectionName,
        subjectId,
        subjectName,
        subjectCode,
        date,
        period,
        startTime,
        endTime,
        room,
        reason,
        status,
        notes,
        createdById,
        createdByName,
        createdAt,
        updatedAt,
      ];
}
