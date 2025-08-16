class LeaveModel {
  final int? idLeave;
  final int? employeeId;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final String? leaveType;
  final String? reason;
  final int? isApprove;
  final int? isApproveBy;
  final DateTime? isApproveOn;
  final String? attachment;
  final String? status;
  final String? firstname;
  final String? lastname;

  LeaveModel({
    this.idLeave,
    this.employeeId,
    this.dateStart,
    this.dateEnd,
    this.leaveType,
    this.reason,
    this.isApprove,
    this.isApproveBy,
    this.isApproveOn,
    this.attachment,
    this.status,
    this.firstname,
    this.lastname,
  });

  // Factory method to create an instance from a JSON map
  factory LeaveModel.fromJson(Map<String, dynamic> json) => LeaveModel(
        idLeave: json['idLeave'] as int?,
        employeeId: json['employeeId'] as int?,
        dateStart: json['dateStart'] != null
            ? DateTime.parse(json['dateStart'])
            : null,
        dateEnd:
            json['dateEnd'] != null ? DateTime.parse(json['dateEnd']) : null,
        leaveType: json['leaveType'] as String?,
        reason: json['reason'] as String?,
        isApprove: json['isApprove'] as int?,
        isApproveBy: json['isApproveBy'] as int?,
        isApproveOn: json['isApproveOn'] != null
            ? DateTime.parse(json['isApproveOn'])
            : null,
        attachment: json['attachment'] as String?,
        status: json['status'] as String?,
        firstname: json['firstname'] as String?,
        lastname: json['lastname'] as String?,
      );

  // Method to convert the instance into a JSON map
  Map<String, dynamic> toJson() => {
        "idLeave": idLeave,
        "employeeId": employeeId,
        "dateStart": dateStart?.toIso8601String(),
        "dateEnd": dateEnd?.toIso8601String(),
        "leaveType": leaveType,
        "reason": reason,
        "isApprove": isApprove,
        "isApproveBy": isApproveBy,
        "isApproveOn": isApproveOn?.toIso8601String(),
        "attachment": attachment,
        "status": status,
        "firstname": firstname,
        "lastname": lastname,
      };

  // copyWith method
  LeaveModel copyWith({
    int? isApprove,
    DateTime? isApproveOn,
  }) {
    return LeaveModel(
      isApprove: isApprove ?? this.isApprove,
      isApproveOn: isApproveOn ?? this.isApproveOn,
    );
  }
}
