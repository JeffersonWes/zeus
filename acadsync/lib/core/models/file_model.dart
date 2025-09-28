import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'file_model.g.dart';

@JsonSerializable()
class FileModel extends Equatable {
  final String id;
  final String name;
  final String originalName;
  final String type; // assignment, document, image, video, etc.
  final String mimeType;
  final int size;
  final String url;
  final String? thumbnailUrl;
  final String uploadedById;
  final String uploadedByName;
  final String? description;
  final List<String> tags;
  final String visibility; // public, private, section, department
  final String? sectionId;
  final String? departmentId;
  final int downloadCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? expiresAt;

  const FileModel({
    required this.id,
    required this.name,
    required this.originalName,
    required this.type,
    required this.mimeType,
    required this.size,
    required this.url,
    this.thumbnailUrl,
    required this.uploadedById,
    required this.uploadedByName,
    this.description,
    this.tags = const [],
    required this.visibility,
    this.sectionId,
    this.departmentId,
    this.downloadCount = 0,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.expiresAt,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) => _$FileModelFromJson(json);
  Map<String, dynamic> toJson() => _$FileModelToJson(this);

  FileModel copyWith({
    String? id,
    String? name,
    String? originalName,
    String? type,
    String? mimeType,
    int? size,
    String? url,
    String? thumbnailUrl,
    String? uploadedById,
    String? uploadedByName,
    String? description,
    List<String>? tags,
    String? visibility,
    String? sectionId,
    String? departmentId,
    int? downloadCount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? expiresAt,
  }) {
    return FileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      originalName: originalName ?? this.originalName,
      type: type ?? this.type,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      uploadedById: uploadedById ?? this.uploadedById,
      uploadedByName: uploadedByName ?? this.uploadedByName,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      visibility: visibility ?? this.visibility,
      sectionId: sectionId ?? this.sectionId,
      departmentId: departmentId ?? this.departmentId,
      downloadCount: downloadCount ?? this.downloadCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  String get formattedSize {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  bool get isImage => mimeType.startsWith('image/');
  bool get isVideo => mimeType.startsWith('video/');
  bool get isDocument => mimeType.contains('pdf') || mimeType.contains('document') || mimeType.contains('text');
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  @override
  List<Object?> get props => [
        id,
        name,
        originalName,
        type,
        mimeType,
        size,
        url,
        thumbnailUrl,
        uploadedById,
        uploadedByName,
        description,
        tags,
        visibility,
        sectionId,
        departmentId,
        downloadCount,
        isActive,
        createdAt,
        updatedAt,
        expiresAt,
      ];
}
