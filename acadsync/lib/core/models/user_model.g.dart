// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => $checkedCreate(
      'User',
      json,
      ($checkedConvert) {
        final val = User(
          id: $checkedConvert('id', (v) => v as String),
          email: $checkedConvert('email', (v) => v as String),
          name: $checkedConvert('full_name', (v) => v as String),
          role: $checkedConvert('role', (v) => v as String),
          profilePicture:
              $checkedConvert('profile_picture', (v) => v as String?),
          phone: $checkedConvert('phone', (v) => v as String?),
          createdAt: $checkedConvert('created_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          isActive: $checkedConvert('is_active', (v) => v as bool?),
          profile: $checkedConvert(
              'profile',
              (v) => v == null
                  ? null
                  : UserProfile.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
      fieldKeyMap: const {
        'name': 'full_name',
        'profilePicture': 'profile_picture',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at',
        'isActive': 'is_active'
      },
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'full_name': instance.name,
      'role': instance.role,
      'profile_picture': instance.profilePicture,
      'phone': instance.phone,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'is_active': instance.isActive,
      'profile': instance.profile?.toJson(),
    };

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => $checkedCreate(
      'UserProfile',
      json,
      ($checkedConvert) {
        final val = UserProfile(
          departmentId: $checkedConvert('department_id', (v) => v as String?),
          departmentName:
              $checkedConvert('department_name', (v) => v as String?),
          sectionId: $checkedConvert('section_id', (v) => v as String?),
          sectionName: $checkedConvert('section_name', (v) => v as String?),
          year: $checkedConvert('year', (v) => v as String?),
          semester: $checkedConvert('semester', (v) => v as String?),
          employeeId: $checkedConvert('employee_id', (v) => v as String?),
          studentId: $checkedConvert('student_id', (v) => v as String?),
          designation: $checkedConvert('designation', (v) => v as String?),
          subjects: $checkedConvert('subjects',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          tutorSection: $checkedConvert('tutor_section', (v) => v as String?),
          address: $checkedConvert('address', (v) => v as String?),
          dateOfBirth: $checkedConvert('date_of_birth',
              (v) => v == null ? null : DateTime.parse(v as String)),
          gender: $checkedConvert('gender', (v) => v as String?),
          bloodGroup: $checkedConvert('blood_group', (v) => v as String?),
          emergencyContact:
              $checkedConvert('emergency_contact', (v) => v as String?),
          parentContact: $checkedConvert('parent_contact', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'departmentId': 'department_id',
        'departmentName': 'department_name',
        'sectionId': 'section_id',
        'sectionName': 'section_name',
        'employeeId': 'employee_id',
        'studentId': 'student_id',
        'tutorSection': 'tutor_section',
        'dateOfBirth': 'date_of_birth',
        'bloodGroup': 'blood_group',
        'emergencyContact': 'emergency_contact',
        'parentContact': 'parent_contact'
      },
    );

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'department_id': instance.departmentId,
      'department_name': instance.departmentName,
      'section_id': instance.sectionId,
      'section_name': instance.sectionName,
      'year': instance.year,
      'semester': instance.semester,
      'employee_id': instance.employeeId,
      'student_id': instance.studentId,
      'designation': instance.designation,
      'subjects': instance.subjects,
      'tutor_section': instance.tutorSection,
      'address': instance.address,
      'date_of_birth': instance.dateOfBirth?.toIso8601String(),
      'gender': instance.gender,
      'blood_group': instance.bloodGroup,
      'emergency_contact': instance.emergencyContact,
      'parent_contact': instance.parentContact,
    };
