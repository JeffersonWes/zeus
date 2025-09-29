import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'section_model.g.dart';

@JsonSerializable()
class Section extends Equatable {
  final String id;
  final String name;
  @JsonKey(name: 'department_id')
  final String departmentId;
  final String? departmentName;
  final int year;
  final String? semester;
  @JsonKey(name: 'tutor_id')
  final String? tutorId;
  final String? tutorName;
  final int totalStudents;
  final int maxCapacity;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @JsonKey(name: 'is_deleted')
  final bool isDeleted;

  const Section({
    required this.id,
    required this.name,
    required this.departmentId,
    this.departmentName,
    required this.year,
    this.semester,
    this.tutorId,
    this.tutorName,
    this.totalStudents = 0,
    this.maxCapacity = 60,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  factory Section.fromJson(Map<String, dynamic> json) => _$SectionFromJson(json);
  Map<String, dynamic> toJson() => _$SectionToJson(this);

  Section copyWith({
    String? id,
    String? name,
    String? departmentId,
    String? departmentName,
    int? year,
    String? semester,
    String? tutorId,
    String? tutorName,
    int? totalStudents,
    int? maxCapacity,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return Section(
      id: id ?? this.id,
      name: name ?? this.name,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      year: year ?? this.year,
      semester: semester ?? this.semester,
      tutorId: tutorId ?? this.tutorId,
      tutorName: tutorName ?? this.tutorName,
      totalStudents: totalStudents ?? this.totalStudents,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        departmentId,
        departmentName,
        year,
        semester,
        tutorId,
        tutorName,
        totalStudents,
        maxCapacity,
        isActive,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
