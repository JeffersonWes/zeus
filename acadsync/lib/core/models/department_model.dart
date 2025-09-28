import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'department_model.g.dart';

@JsonSerializable()
class Department extends Equatable {
  final String id;
  final String name;
  final String code;
  final String? description;
  final String? hodId;
  final String? hodName;
  final int totalSections;
  final int totalStudents;
  final int totalTeachers;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Department({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    this.hodId,
    this.hodName,
    this.totalSections = 0,
    this.totalStudents = 0,
    this.totalTeachers = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Department.fromJson(Map<String, dynamic> json) => _$DepartmentFromJson(json);
  Map<String, dynamic> toJson() => _$DepartmentToJson(this);

  Department copyWith({
    String? id,
    String? name,
    String? code,
    String? description,
    String? hodId,
    String? hodName,
    int? totalSections,
    int? totalStudents,
    int? totalTeachers,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Department(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      description: description ?? this.description,
      hodId: hodId ?? this.hodId,
      hodName: hodName ?? this.hodName,
      totalSections: totalSections ?? this.totalSections,
      totalStudents: totalStudents ?? this.totalStudents,
      totalTeachers: totalTeachers ?? this.totalTeachers,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        description,
        hodId,
        hodName,
        totalSections,
        totalStudents,
        totalTeachers,
        isActive,
        createdAt,
        updatedAt,
      ];
}
