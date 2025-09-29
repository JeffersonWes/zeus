import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'department_model.dart';
import 'section_model.dart';

part 'public_api_models.g.dart';

@JsonSerializable()
class PublicDepartmentsResponse extends Equatable {
  final List<Department> departments;

  const PublicDepartmentsResponse({
    required this.departments,
  });

  factory PublicDepartmentsResponse.fromJson(Map<String, dynamic> json) => 
      _$PublicDepartmentsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PublicDepartmentsResponseToJson(this);

  @override
  List<Object?> get props => [departments];
}

@JsonSerializable()
class PublicSectionsResponse extends Equatable {
  final List<Section>? sections;

  const PublicSectionsResponse({
    this.sections,
  });

  factory PublicSectionsResponse.fromJson(Map<String, dynamic> json) => 
      _$PublicSectionsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PublicSectionsResponseToJson(this);

  @override
  List<Object?> get props => [sections];
}
