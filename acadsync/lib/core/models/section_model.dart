import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'section_model.g.dart';

@JsonSerializable()
class Section extends Equatable {
  final String id;
  final String name;
  final String departmentId;
  final String departmentName;
  final String year;
  final String semester;
  final String? tutorId;
  final String? tutorName;
  final int totalStudents;
  final int maxCapacity;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Section({
    required this.id,
    required this.name,
    required this.departmentId,
    required this.departmentName,
    required this.year,
    required this.semester,
    this.tutorId,
    this.tutorName,
    this.totalStudents = 0,
    this.maxCapacity = 60,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Section.fromJson(Map<String, dynamic> json) => _$SectionFromJson(json);
  Map<String, dynamic> toJson() => _$SectionToJson(this);

  Section copyWith({
    String? id,
    String? name,
    String? departmentId,
    String? departmentName,
    String? year,
    String? semester,
    String? tutorId,
    String? tutorName,
    int? totalStudents,
    int? maxCapacity,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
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
      ];
}
