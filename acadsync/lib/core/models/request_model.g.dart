// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Request _$RequestFromJson(Map<String, dynamic> json) => $checkedCreate(
      'Request',
      json,
      ($checkedConvert) {
        final val = Request(
          id: $checkedConvert('id', (v) => v as String),
          type: $checkedConvert('type', (v) => v as String),
          studentId: $checkedConvert('student_id', (v) => v as String),
          studentName: $checkedConvert('student_name', (v) => v as String),
          studentRollNo: $checkedConvert('student_roll_no', (v) => v as String),
          sectionId: $checkedConvert('section_id', (v) => v as String),
          sectionName: $checkedConvert('section_name', (v) => v as String),
          title: $checkedConvert('title', (v) => v as String),
          description: $checkedConvert('description', (v) => v as String),
          fromDate:
              $checkedConvert('from_date', (v) => DateTime.parse(v as String)),
          toDate:
              $checkedConvert('to_date', (v) => DateTime.parse(v as String)),
          totalDays: $checkedConvert('total_days', (v) => (v as num).toInt()),
          status: $checkedConvert('status', (v) => v as String),
          rejectionReason:
              $checkedConvert('rejection_reason', (v) => v as String?),
          attachments: $checkedConvert(
              'attachments',
              (v) =>
                  (v as List<dynamic>?)?.map((e) => e as String).toList() ??
                  const []),
          parentContact: $checkedConvert('parent_contact', (v) => v as String?),
          emergencyContact:
              $checkedConvert('emergency_contact', (v) => v as String?),
          createdById: $checkedConvert('created_by_id', (v) => v as String),
          createdByName: $checkedConvert('created_by_name', (v) => v as String),
          createdAt:
              $checkedConvert('created_at', (v) => DateTime.parse(v as String)),
          updatedAt: $checkedConvert('updated_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          approvals: $checkedConvert(
              'approvals',
              (v) =>
                  (v as List<dynamic>?)
                      ?.map((e) =>
                          RequestApproval.fromJson(e as Map<String, dynamic>))
                      .toList() ??
                  const []),
        );
        return val;
      },
      fieldKeyMap: const {
        'studentId': 'student_id',
        'studentName': 'student_name',
        'studentRollNo': 'student_roll_no',
        'sectionId': 'section_id',
        'sectionName': 'section_name',
        'fromDate': 'from_date',
        'toDate': 'to_date',
        'totalDays': 'total_days',
        'rejectionReason': 'rejection_reason',
        'parentContact': 'parent_contact',
        'emergencyContact': 'emergency_contact',
        'createdById': 'created_by_id',
        'createdByName': 'created_by_name',
        'createdAt': 'created_at',
        'updatedAt': 'updated_at'
      },
    );

Map<String, dynamic> _$RequestToJson(Request instance) => <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'student_id': instance.studentId,
      'student_name': instance.studentName,
      'student_roll_no': instance.studentRollNo,
      'section_id': instance.sectionId,
      'section_name': instance.sectionName,
      'title': instance.title,
      'description': instance.description,
      'from_date': instance.fromDate.toIso8601String(),
      'to_date': instance.toDate.toIso8601String(),
      'total_days': instance.totalDays,
      'status': instance.status,
      'rejection_reason': instance.rejectionReason,
      'attachments': instance.attachments,
      'parent_contact': instance.parentContact,
      'emergency_contact': instance.emergencyContact,
      'created_by_id': instance.createdById,
      'created_by_name': instance.createdByName,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'approvals': instance.approvals.map((e) => e.toJson()).toList(),
    };

RequestApproval _$RequestApprovalFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RequestApproval',
      json,
      ($checkedConvert) {
        final val = RequestApproval(
          id: $checkedConvert('id', (v) => v as String),
          requestId: $checkedConvert('request_id', (v) => v as String),
          approverId: $checkedConvert('approver_id', (v) => v as String),
          approverName: $checkedConvert('approver_name', (v) => v as String),
          approverRole: $checkedConvert('approver_role', (v) => v as String),
          status: $checkedConvert('status', (v) => v as String),
          comments: $checkedConvert('comments', (v) => v as String?),
          approvedAt: $checkedConvert('approved_at',
              (v) => v == null ? null : DateTime.parse(v as String)),
          createdAt:
              $checkedConvert('created_at', (v) => DateTime.parse(v as String)),
        );
        return val;
      },
      fieldKeyMap: const {
        'requestId': 'request_id',
        'approverId': 'approver_id',
        'approverName': 'approver_name',
        'approverRole': 'approver_role',
        'approvedAt': 'approved_at',
        'createdAt': 'created_at'
      },
    );

Map<String, dynamic> _$RequestApprovalToJson(RequestApproval instance) =>
    <String, dynamic>{
      'id': instance.id,
      'request_id': instance.requestId,
      'approver_id': instance.approverId,
      'approver_name': instance.approverName,
      'approver_role': instance.approverRole,
      'status': instance.status,
      'comments': instance.comments,
      'approved_at': instance.approvedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };
