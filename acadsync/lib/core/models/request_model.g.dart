// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Request _$RequestFromJson(Map<String, dynamic> json) => Request(
      id: json['id'] as String,
      type: json['type'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      studentRollNo: json['studentRollNo'] as String,
      sectionId: json['sectionId'] as String,
      sectionName: json['sectionName'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      fromDate: DateTime.parse(json['fromDate'] as String),
      toDate: DateTime.parse(json['toDate'] as String),
      totalDays: (json['totalDays'] as num).toInt(),
      status: json['status'] as String,
      rejectionReason: json['rejectionReason'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      parentContact: json['parentContact'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      createdById: json['createdById'] as String,
      createdByName: json['createdByName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      approvals: (json['approvals'] as List<dynamic>?)
              ?.map((e) => RequestApproval.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$RequestToJson(Request instance) => <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'studentId': instance.studentId,
      'studentName': instance.studentName,
      'studentRollNo': instance.studentRollNo,
      'sectionId': instance.sectionId,
      'sectionName': instance.sectionName,
      'title': instance.title,
      'description': instance.description,
      'fromDate': instance.fromDate.toIso8601String(),
      'toDate': instance.toDate.toIso8601String(),
      'totalDays': instance.totalDays,
      'status': instance.status,
      'rejectionReason': instance.rejectionReason,
      'attachments': instance.attachments,
      'parentContact': instance.parentContact,
      'emergencyContact': instance.emergencyContact,
      'createdById': instance.createdById,
      'createdByName': instance.createdByName,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'approvals': instance.approvals,
    };

RequestApproval _$RequestApprovalFromJson(Map<String, dynamic> json) =>
    RequestApproval(
      id: json['id'] as String,
      requestId: json['requestId'] as String,
      approverId: json['approverId'] as String,
      approverName: json['approverName'] as String,
      approverRole: json['approverRole'] as String,
      status: json['status'] as String,
      comments: json['comments'] as String?,
      approvedAt: json['approvedAt'] == null
          ? null
          : DateTime.parse(json['approvedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$RequestApprovalToJson(RequestApproval instance) =>
    <String, dynamic>{
      'id': instance.id,
      'requestId': instance.requestId,
      'approverId': instance.approverId,
      'approverName': instance.approverName,
      'approverRole': instance.approverRole,
      'status': instance.status,
      'comments': instance.comments,
      'approvedAt': instance.approvedAt?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };
