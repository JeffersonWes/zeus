// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'NotificationModel',
      json,
      ($checkedConvert) {
        final val = NotificationModel(
          id: $checkedConvert('id', (v) => v as String),
          title: $checkedConvert('title', (v) => v as String),
          message: $checkedConvert('message', (v) => v as String),
          type: $checkedConvert('type', (v) => v as String),
          priority: $checkedConvert('priority', (v) => v as String),
          actionType: $checkedConvert('action_type', (v) => v as String?),
          actionData: $checkedConvert('action_data', (v) => v as String?),
          recipientId: $checkedConvert('recipient_id', (v) => v as String),
          recipientType: $checkedConvert('recipient_type', (v) => v as String),
          senderId: $checkedConvert('sender_id', (v) => v as String?),
          senderName: $checkedConvert('sender_name', (v) => v as String?),
          isRead: $checkedConvert('is_read', (v) => v as bool? ?? false),
          isArchived:
              $checkedConvert('is_archived', (v) => v as bool? ?? false),
          createdAt:
              $checkedConvert('created_at', (v) => DateTime.parse(v as String)),
          readAt: $checkedConvert(
              'read_at', (v) => v == null ? null : DateTime.parse(v as String)),
          expiresAt: $checkedConvert('expires_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'actionType': 'action_type',
        'actionData': 'action_data',
        'recipientId': 'recipient_id',
        'recipientType': 'recipient_type',
        'senderId': 'sender_id',
        'senderName': 'sender_name',
        'isRead': 'is_read',
        'isArchived': 'is_archived',
        'createdAt': 'created_at',
        'readAt': 'read_at',
        'expiresAt': 'expires_at'
      },
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'type': instance.type,
      'priority': instance.priority,
      'action_type': instance.actionType,
      'action_data': instance.actionData,
      'recipient_id': instance.recipientId,
      'recipient_type': instance.recipientType,
      'sender_id': instance.senderId,
      'sender_name': instance.senderName,
      'is_read': instance.isRead,
      'is_archived': instance.isArchived,
      'created_at': instance.createdAt.toIso8601String(),
      'read_at': instance.readAt?.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
    };
