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

  factory FileModel.fromJson(Map<String, dynamic> json) {
    // Handle backend's simple FileInfo format
    if (json.containsKey('key') && !json.containsKey('id')) {
      final key = json['key'] as String? ?? '';
      final uploaderId = _extractUploaderId(key);

      return FileModel(
        id: key,
        name: key,
        originalName: json['name'] as String? ?? key,
        type: 'document',
        mimeType: _inferMimeType(json['name'] as String? ?? key),
        size: (json['size'] as num?)?.toInt() ?? 0,
        url: json['download_url'] as String? ?? '',
        uploadedById: uploaderId,
        uploadedByName: '',
        visibility: (json['visibility'] as String?)?.toLowerCase() ?? 'private',
        createdAt: json['last_modified'] != null
            ? DateTime.parse(json['last_modified'] as String)
            : DateTime.now(),
      );
    }
    return _$FileModelFromJson(json);
  }
  
  Map<String, dynamic> toJson() => _$FileModelToJson(this);
  
  static String _inferMimeType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'txt':
        return 'text/plain';
      default:
        return 'application/octet-stream';
    }
  }

  static String _extractUploaderId(String key) {
    if (key.isEmpty) return 'unknown';
    final segments = key.split('/');
    if (segments.length >= 2 && segments[1].isNotEmpty) {
      return segments[1];
    }
    return 'unknown';
  }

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
