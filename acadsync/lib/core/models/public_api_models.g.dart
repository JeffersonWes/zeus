// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_api_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicDepartmentsResponse _$PublicDepartmentsResponseFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'PublicDepartmentsResponse',
      json,
      ($checkedConvert) {
        final val = PublicDepartmentsResponse(
          departments: $checkedConvert(
              'departments',
              (v) => (v as List<dynamic>)
                  .map((e) => Department.fromJson(e as Map<String, dynamic>))
                  .toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$PublicDepartmentsResponseToJson(
        PublicDepartmentsResponse instance) =>
    <String, dynamic>{
      'departments': instance.departments.map((e) => e.toJson()).toList(),
    };

PublicSectionsResponse _$PublicSectionsResponseFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'PublicSectionsResponse',
      json,
      ($checkedConvert) {
        final val = PublicSectionsResponse(
          sections: $checkedConvert(
              'sections',
              (v) => (v as List<dynamic>?)
                  ?.map((e) => Section.fromJson(e as Map<String, dynamic>))
                  .toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$PublicSectionsResponseToJson(
        PublicSectionsResponse instance) =>
    <String, dynamic>{
      'sections': instance.sections?.map((e) => e.toJson()).toList(),
    };
