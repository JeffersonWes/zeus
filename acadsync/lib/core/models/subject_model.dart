import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'subject_model.g.dart';

@JsonSerializable()
class Subject extends Equatable {
  final String id;
  final String name;
  final String code;
  final String departmentId;
  final String? departmentName;
  final String year;
  final String semester;
  final int credits;
  final String type; // theory, practical, lab
  final String? description;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.departmentId,
    this.departmentName,
    required this.year,
    required this.semester,
    required this.credits,
    required this.type,
    this.description,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);

    final yearValue = normalized['year'];
    if (yearValue is int) {
      normalized['year'] = yearValue.toString();
    }

    final semesterValue = normalized['semester'];
    if (semesterValue is int) {
      normalized['semester'] = semesterValue.toString();
    }

    normalized['type'] = (normalized['type'] ?? 'theory').toString();

    return _$SubjectFromJson(normalized);
  }
  Map<String, dynamic> toJson() => _$SubjectToJson(this);

  Subject copyWith({
    String? id,
    String? name,
    String? code,
    String? departmentId,
    String? departmentName,
    String? year,
    String? semester,
    int? credits,
    String? type,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      year: year ?? this.year,
      semester: semester ?? this.semester,
      credits: credits ?? this.credits,
      type: type ?? this.type,
      description: description ?? this.description,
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
        departmentId,
        departmentName,
        year,
        semester,
        credits,
        type,
        description,
        isActive,
        createdAt,
        updatedAt,
      ];
}
