import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User extends Equatable {
  final String id;
  final String email;
  @JsonKey(name: 'full_name')
  final String name;
  final String role;
  final String? profilePicture;
  final String? phone;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? isActive;
  final UserProfile? profile;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.profilePicture,
    this.phone,
    this.createdAt,
    this.updatedAt,
    this.isActive,
    this.profile,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? profilePicture,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    UserProfile? profile,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      profilePicture: profilePicture ?? this.profilePicture,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      profile: profile ?? this.profile,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        role,
        profilePicture,
        phone,
        createdAt,
        updatedAt,
        isActive,
        profile,
      ];
}

@JsonSerializable()
class UserProfile extends Equatable {
  final String? departmentId;
  final String? departmentName;
  final String? sectionId;
  final String? sectionName;
  final String? year;
  final String? semester;
  final String? employeeId;
  final String? studentId;
  final String? designation;
  final List<String>? subjects;
  final String? tutorSection;
  final String? address;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? emergencyContact;
  final String? parentContact;

  const UserProfile({
    this.departmentId,
    this.departmentName,
    this.sectionId,
    this.sectionName,
    this.year,
    this.semester,
    this.employeeId,
    this.studentId,
    this.designation,
    this.subjects,
    this.tutorSection,
    this.address,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.emergencyContact,
    this.parentContact,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);
  Map<String, dynamic> toJson() => _$UserProfileToJson(this);

  UserProfile copyWith({
    String? departmentId,
    String? departmentName,
    String? sectionId,
    String? sectionName,
    String? year,
    String? semester,
    String? employeeId,
    String? studentId,
    String? designation,
    List<String>? subjects,
    String? tutorSection,
    String? address,
    DateTime? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? emergencyContact,
    String? parentContact,
  }) {
    return UserProfile(
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      year: year ?? this.year,
      semester: semester ?? this.semester,
      employeeId: employeeId ?? this.employeeId,
      studentId: studentId ?? this.studentId,
      designation: designation ?? this.designation,
      subjects: subjects ?? this.subjects,
      tutorSection: tutorSection ?? this.tutorSection,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      parentContact: parentContact ?? this.parentContact,
    );
  }

  @override
  List<Object?> get props => [
        departmentId,
        departmentName,
        sectionId,
        sectionName,
        year,
        semester,
        employeeId,
        studentId,
        designation,
        subjects,
        tutorSection,
        address,
        dateOfBirth,
        gender,
        bloodGroup,
        emergencyContact,
        parentContact,
      ];
}
