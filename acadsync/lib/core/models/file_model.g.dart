// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FileModel _$FileModelFromJson(Map<String, dynamic> json) => $checkedCreate(
      'FileModel',
      json,
      ($checkedConvert) {
        final val = FileModel(
          id: $checkedConvert('id', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          originalName: $checkedConvert('original_name', (v) => v as String),
          type: $checkedConvert('type', (v) => v as String),
          mimeType: $checkedConvert('mime_type', (v) => v as String),
          size: $checkedConvert('size', (v) => (v as num).toInt()),
          url: $checkedConvert('url', (v) => v as String),
          thumbnailUrl: $checkedConvert('thumbnail_url', (v) => v as String?),
          uploadedById: $checkedConvert('uploaded_by_id', (v) => v as String),
          uploadedByName:
              $checkedConvert('uploaded_by_name', (v) => v as String),
          description: $checkedConvert('description', (v) => v as String?),
          tags: $checkedConvert(
              'tags',
              (v) =>
                  (v as List<dynamic>?)?.map((e) => e as String).toList() ??
                  const []),
          visibility: $checkedConvert('visibility', (v) => v as String),
          sectionId: $checkedConvert('section_id', (v) => v as String?),
          departmentId: $checkedConvert('department_id', (v) => v as String?),
          downloadCount: $checkedConvert(
              'download_count', (v) => (v as num?)?.toInt() ?? 0),
          isActive: $checkedConvert('is_active', (v) => v as bool? ?? true),
          createdAt:
              $checkedConvert('created_at', (v) => DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          expiresAt: $checkedConvert('expires_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'originalName': 'original_name',
        'mimeType': 'mime_type',
        'thumbnailUrl': 'thumbnail_url',
        'uploadedById': 'uploaded_by_id',
        'uploadedByName': 'uploaded_by_name',
        'sectionId': 'section_id',
        'departmentId': 'department_id',
        'downloadCount': 'download_count',
        'isActive': 'is_active',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at',
        'expiresAt': 'expires_at'
      },
    );

Map<String, dynamic> _$FileModelToJson(FileModel instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'original_name': instance.originalName,
      'type': instance.type,
      'mime_type': instance.mimeType,
      'size': instance.size,
      'url': instance.url,
      'thumbnail_url': instance.thumbnailUrl,
      'uploaded_by_id': instance.uploadedById,
      'uploaded_by_name': instance.uploadedByName,
      'description': instance.description,
      'tags': instance.tags,
      'visibility': instance.visibility,
      'section_id': instance.sectionId,
      'department_id': instance.departmentId,
      'download_count': instance.downloadCount,
      'is_active': instance.isActive,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
    };
