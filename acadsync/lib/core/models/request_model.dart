import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'request_model.g.dart';

@JsonSerializable()
class Request extends Equatable {
  final String id;
  final String type; // onduty, leave
  final String studentId;
  final String studentName;
  final String studentRollNo;
  final String sectionId;
  final String sectionName;
  final String title;
  final String description;
  final DateTime fromDate;
  final DateTime toDate;
  final int totalDays;
  final String status; // pending, approved, rejected
  final String? rejectionReason;
  final List<String> attachments;
  final String? parentContact;
  final String? emergencyContact;
  final String createdById;
  final String createdByName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<RequestApproval> approvals;

  const Request({
    required this.id,
    required this.type,
    required this.studentId,
    required this.studentName,
    required this.studentRollNo,
    required this.sectionId,
    required this.sectionName,
    required this.title,
    required this.description,
    required this.fromDate,
    required this.toDate,
    required this.totalDays,
    required this.status,
    this.rejectionReason,
    this.attachments = const [],
    this.parentContact,
    this.emergencyContact,
    required this.createdById,
    required this.createdByName,
    required this.createdAt,
    this.updatedAt,
    this.approvals = const [],
  });

  factory Request.fromJson(Map<String, dynamic> json) => _$RequestFromJson(json);
  Map<String, dynamic> toJson() => _$RequestToJson(this);

  Request copyWith({
    String? id,
    String? type,
    String? studentId,
    String? studentName,
    String? studentRollNo,
    String? sectionId,
    String? sectionName,
    String? title,
    String? description,
    DateTime? fromDate,
    DateTime? toDate,
    int? totalDays,
    String? status,
    String? rejectionReason,
    List<String>? attachments,
    String? parentContact,
    String? emergencyContact,
    String? createdById,
    String? createdByName,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<RequestApproval>? approvals,
  }) {
    return Request(
      id: id ?? this.id,
      type: type ?? this.type,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentRollNo: studentRollNo ?? this.studentRollNo,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      title: title ?? this.title,
      description: description ?? this.description,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      totalDays: totalDays ?? this.totalDays,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      attachments: attachments ?? this.attachments,
      parentContact: parentContact ?? this.parentContact,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      createdById: createdById ?? this.createdById,
      createdByName: createdByName ?? this.createdByName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      approvals: approvals ?? this.approvals,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isOnDuty => type == 'onduty';
  bool get isLeave => type == 'leave';

  @override
  List<Object?> get props => [
        id,
        type,
        studentId,
        studentName,
        studentRollNo,
        sectionId,
        sectionName,
        title,
        description,
        fromDate,
        toDate,
        totalDays,
        status,
        rejectionReason,
        attachments,
        parentContact,
        emergencyContact,
        createdById,
        createdByName,
        createdAt,
        updatedAt,
        approvals,
      ];
}

@JsonSerializable()
class RequestApproval extends Equatable {
  final String id;
  final String requestId;
  final String approverId;
  final String approverName;
  final String approverRole; // tutor, hod, admin
  final String status; // pending, approved, rejected
  final String? comments;
  final DateTime? approvedAt;
  final DateTime createdAt;

  const RequestApproval({
    required this.id,
    required this.requestId,
    required this.approverId,
    required this.approverName,
    required this.approverRole,
    required this.status,
    this.comments,
    this.approvedAt,
    required this.createdAt,
  });

  factory RequestApproval.fromJson(Map<String, dynamic> json) => _$RequestApprovalFromJson(json);
  Map<String, dynamic> toJson() => _$RequestApprovalToJson(this);

  RequestApproval copyWith({
    String? id,
    String? requestId,
    String? approverId,
    String? approverName,
    String? approverRole,
    String? status,
    String? comments,
    DateTime? approvedAt,
    DateTime? createdAt,
  }) {
    return RequestApproval(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      approverId: approverId ?? this.approverId,
      approverName: approverName ?? this.approverName,
      approverRole: approverRole ?? this.approverRole,
      status: status ?? this.status,
      comments: comments ?? this.comments,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  @override
  List<Object?> get props => [
        id,
        requestId,
        approverId,
        approverName,
        approverRole,
        status,
        comments,
        approvedAt,
        createdAt,
      ];
}
