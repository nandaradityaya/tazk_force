import 'package:equatable/equatable.dart';

class OvertimeModel extends Equatable {
  final int? idOvertime;
  final int? companyId;
  final int? employeeId;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final int? totalHour;
  final String? description;
  final String? report;
  final String? status;
  final String? attachment;
  final int? isApprove;
  final DateTime? isApproveOn;
  final int? isApproveBy;
  final String? approvalStatus;
  final int? createdBy;
  final int? modifiedBy;
  final String? overtimeType;

  OvertimeModel({
    this.idOvertime,
    this.companyId,
    this.employeeId,
    this.dateStart,
    this.dateEnd,
    this.totalHour,
    this.description,
    this.report,
    this.status,
    this.attachment,
    this.isApprove,
    this.isApproveOn,
    this.isApproveBy,
    this.approvalStatus,
    this.createdBy,
    this.modifiedBy,
    this.overtimeType,
  });

  // Factory method to create an instance from a JSON map
  factory OvertimeModel.fromJson(Map<String, dynamic> json) {
    return OvertimeModel(
      idOvertime: json['idOvertime'],
      companyId: json['companyId'],
      employeeId: json['employeeId'],
      dateStart: DateTime.parse(json['dateStart']),
      dateEnd: DateTime.parse(json['dateEnd']),
      totalHour: json['totalHour'],
      description: json['description'],
      report: json['report'],
      status: json['status'],
      attachment: json['attachment'],
      isApprove: json['isApprove'],
      isApproveOn: json['isApproveOn'] != null
          ? DateTime.parse(json['isApproveOn'])
          : null,
      isApproveBy: json['isApproveBy'],
      approvalStatus: json['approvalStatus'],
      createdBy: json['createdBy'],
      modifiedBy: json['modifiedBy'],
      overtimeType: json['overtimeType'],
    );
  }

  // Convert OvertimeModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'idOvertime': idOvertime,
      'companyId': companyId,
      'employeeId': employeeId,
      'dateStart': dateStart?.toIso8601String(),
      'dateEnd': dateEnd?.toIso8601String(),
      'totalHour': totalHour,
      'description': description,
      'report': report,
      'status': status,
      'attachment': attachment,
      'isApprove': isApprove,
      'isApproveOn': isApproveOn?.toIso8601String(),
      'isApproveBy': isApproveBy,
      'approvalStatus': approvalStatus,
      'createdBy': createdBy,
      'modifiedBy': modifiedBy,
      'overtimeType': overtimeType,
    };
  }

  @override
  List<Object?> get props => [
        idOvertime,
        companyId,
        employeeId,
        dateStart,
        dateEnd,
        totalHour,
        description,
        report,
        status,
        attachment,
        isApprove,
        isApproveOn,
        isApproveBy,
        approvalStatus,
        createdBy,
        modifiedBy,
        overtimeType,
      ];

  // copyWith method
  OvertimeModel copyWith({
    int? isApprove,
    DateTime? isApproveOn,
  }) {
    return OvertimeModel(
      isApprove: isApprove ?? this.isApprove,
      isApproveOn: isApproveOn ?? this.isApproveOn,
    );
  }
}
