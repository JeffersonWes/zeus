// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FileModel _$FileModelFromJson(Map<String, dynamic> json) => FileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      originalName: json['originalName'] as String,
      type: json['type'] as String,
      mimeType: json['mimeType'] as String,
      size: (json['size'] as num).toInt(),
      url: json['url'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      uploadedById: json['uploadedById'] as String,
      uploadedByName: json['uploadedByName'] as String,
      description: json['description'] as String?,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      visibility: json['visibility'] as String,
      sectionId: json['sectionId'] as String?,
      departmentId: json['departmentId'] as String?,
      downloadCount: (json['downloadCount'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$FileModelToJson(FileModel instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'originalName': instance.originalName,
      'type': instance.type,
      'mimeType': instance.mimeType,
      'size': instance.size,
      'url': instance.url,
      'thumbnailUrl': instance.thumbnailUrl,
      'uploadedById': instance.uploadedById,
      'uploadedByName': instance.uploadedByName,
      'description': instance.description,
      'tags': instance.tags,
      'visibility': instance.visibility,
      'sectionId': instance.sectionId,
      'departmentId': instance.departmentId,
      'downloadCount': instance.downloadCount,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'expiresAt': instance.expiresAt?.toIso8601String(),
    };
