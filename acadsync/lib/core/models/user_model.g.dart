// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['full_name'] as String,
      role: json['role'] as String,
      profilePicture: json['profilePicture'] as String?,
      phone: json['phone'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      isActive: json['isActive'] as bool?,
      profile: json['profile'] == null
          ? null
          : UserProfile.fromJson(json['profile'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'full_name': instance.name,
      'role': instance.role,
      'profilePicture': instance.profilePicture,
      'phone': instance.phone,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'isActive': instance.isActive,
      'profile': instance.profile,
    };

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => UserProfile(
      departmentId: json['departmentId'] as String?,
      departmentName: json['departmentName'] as String?,
      sectionId: json['sectionId'] as String?,
      sectionName: json['sectionName'] as String?,
      year: json['year'] as String?,
      semester: json['semester'] as String?,
      employeeId: json['employeeId'] as String?,
      studentId: json['studentId'] as String?,
      designation: json['designation'] as String?,
      subjects: (json['subjects'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      tutorSection: json['tutorSection'] as String?,
      address: json['address'] as String?,
      dateOfBirth: json['dateOfBirth'] == null
          ? null
          : DateTime.parse(json['dateOfBirth'] as String),
      gender: json['gender'] as String?,
      bloodGroup: json['bloodGroup'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      parentContact: json['parentContact'] as String?,
    );

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'departmentId': instance.departmentId,
      'departmentName': instance.departmentName,
      'sectionId': instance.sectionId,
      'sectionName': instance.sectionName,
      'year': instance.year,
      'semester': instance.semester,
      'employeeId': instance.employeeId,
      'studentId': instance.studentId,
      'designation': instance.designation,
      'subjects': instance.subjects,
      'tutorSection': instance.tutorSection,
      'address': instance.address,
      'dateOfBirth': instance.dateOfBirth?.toIso8601String(),
      'gender': instance.gender,
      'bloodGroup': instance.bloodGroup,
      'emergencyContact': instance.emergencyContact,
      'parentContact': instance.parentContact,
    };
