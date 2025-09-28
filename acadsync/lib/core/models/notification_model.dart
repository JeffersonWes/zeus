import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'notification_model.g.dart';

@JsonSerializable()
class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String message;
  final String type; // substitution, request, announcement, system
  final String priority; // low, medium, high, urgent
  final String? actionType; // navigate, approve, reject, view
  final String? actionData; // JSON string with action parameters
  final String recipientId;
  final String recipientType; // user, section, department, all
  final String? senderId;
  final String? senderName;
  final bool isRead;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? expiresAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.priority,
    this.actionType,
    this.actionData,
    required this.recipientId,
    required this.recipientType,
    this.senderId,
    this.senderName,
    this.isRead = false,
    this.isArchived = false,
    required this.createdAt,
    this.readAt,
    this.expiresAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => _$NotificationModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    String? priority,
    String? actionType,
    String? actionData,
    String? recipientId,
    String? recipientType,
    String? senderId,
    String? senderName,
    bool? isRead,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? readAt,
    DateTime? expiresAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      actionType: actionType ?? this.actionType,
      actionData: actionData ?? this.actionData,
      recipientId: recipientId ?? this.recipientId,
      recipientType: recipientType ?? this.recipientType,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      isRead: isRead ?? this.isRead,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  bool get isUnread => !isRead;
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isUrgent => priority == 'urgent';
  bool get isHigh => priority == 'high';
  bool get hasAction => actionType != null;

  @override
  List<Object?> get props => [
        id,
        title,
        message,
        type,
        priority,
        actionType,
        actionData,
        recipientId,
        recipientType,
        senderId,
        senderName,
        isRead,
        isArchived,
        createdAt,
        readAt,
        expiresAt,
      ];
}
