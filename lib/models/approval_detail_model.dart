class ApprovalDetailModel {
  final int? idApproval;
  final int? referenceId;
  final String? module;
  final String? isApprove;
  final DateTime? isApproveOn;
  final String? isApproveNote;
  final String? fullname;
  final DateTime? createdOn;
  // final LeaveModel? leaveDetail;
  final ApprovalModel? approvalDetail;
  // final OvertimeModel? overtimeDetail;
  // final ReimbursementModel? reimbursementDetail;
  // final AbsenceModel? absenDetail;

  ApprovalDetailModel({
    this.idApproval,
    this.referenceId,
    this.module,
    this.isApprove,
    this.isApproveOn,
    this.isApproveNote,
    this.fullname,
    this.createdOn,
    // this.leaveDetail,
    this.approvalDetail,
    // this.overtimeDetail,
    // this.reimbursementDetail,
    // this.absenDetail,
  });

  factory ApprovalDetailModel.fromJson(Map<String, dynamic> json) {
    try {
      final idApproval = json['data']['idApproval'] != null
          ? json['data']['idApproval'] as int
          : 0; // Default ke 0 jika null

      final isApproveOn = json['data']['isApproveOn'] != null
          ? DateTime.tryParse(json['data']['isApproveOn'])
          : null;

      final createdOn = json['data']['createdOn'] != null
          ? DateTime.parse(json['data']['createdOn'])
          : DateTime.now();

      return ApprovalDetailModel(
        idApproval: idApproval,
        referenceId: json['data']['referenceId'] as int?,
        module: json['data']['module'] as String?,
        isApprove: json['data']['isApprove'] as String?,
        isApproveOn: isApproveOn,
        isApproveNote: json['data']['isApproveNote'] as String?,
        fullname: json['data']['fullname'] as String?,
        createdOn: createdOn,
        // leaveDetail: LeaveModel.fromJson(json['data']['detail'] ?? {}),
        approvalDetail: ApprovalModel.fromJson(json['data']['detail'] ?? {}),
        // overtimeDetail: OvertimeModel.fromJson(json['data']['detail'] ?? {}),
        // reimbursementDetail:
        //     ReimbursementModel.fromJson(json['data']['detail'] ?? {}),
        // absenDetail: AbsenceModel.fromJson(json['data']['detail'] ?? {}),
      );
    } catch (e) {
      throw Exception('Failed to parse ApprovalDetailModel: $e');
    }
  }
}

class ApprovalModel {
  final int? idLeave;
  final int? employeeId;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final String? leaveType;
  final String? reason;
  final String? approvalStatus;
  final int? isApprove;
  final int? isApproveBy;
  final DateTime? isApproveOn;
  final String? attachment;
  final String? attachment2;
  final String? attachment3;
  final String? status;
  final int? isApproveAtasan;
  final int? isApproveAtasanBy;
  final DateTime? isApproveAtasanOn;
  final String? isApproveNote;
  final String? isApproveLeader;
  final int? isApproveLeaderBy;
  final DateTime? isApproveLeaderOn;
  final String? isApproveLeaderNote;
  final String? isApproveHc;
  final int? isApproveHcBy;
  final DateTime? isApproveHcOn;
  final String? isApproveHcNote;
  final int? idOvertime;
  final int? companyId;
  final int? totalHour;
  final String? overtimeType;
  final String? description;
  final String? report;
  final int? isApproveManager;
  final DateTime? isApproveManagerOn;
  final int? isApproveManagerBy;
  final String? approvalManagerStatus;
  final String? approvalManagerNote;
  final int? isApproveAdmin;
  final DateTime? isApproveAdminOn;
  final int? isApproveAdminBy;
  final String? approvalAdminStatus;
  final String? approvalAdminNote;
  final int? idReimburse;
  final String? uuid;
  final DateTime? dateReimburse;
  final int? reimburseTypeId;
  final int? amount;
  final int? isApproveHr;
  final int? isApproveHrBy;
  final DateTime? isApproveHrOn;
  final int? idAbsence;
  final DateTime? absenceDate;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final DateTime? checkPoint;
  final String? latitude;
  final String? longitude;
  final int? officeId;
  final String? photoIn;
  final String? photoOut;
  final String? photoCheck;
  final String? statusCheckIn;
  final String? statusCheckPoint;
  final String? statusCheckOut;
  final DateTime? checkInRevision;
  final DateTime? checkOutRevision;
  final DateTime? checkPointRevision;
  final String? revisionDescription;
  final String? statusRevision;
  final int? deleted;
  final DateTime? createdOn;
  final int? createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;
  final String? fullname;

  ApprovalModel({
    this.idLeave,
    this.employeeId,
    this.dateStart,
    this.dateEnd,
    this.leaveType,
    this.reason,
    this.approvalStatus,
    this.isApprove,
    this.isApproveBy,
    this.isApproveOn,
    this.attachment,
    this.attachment2,
    this.attachment3,
    this.status,
    this.isApproveAtasan,
    this.isApproveAtasanBy,
    this.isApproveAtasanOn,
    this.isApproveNote,
    this.isApproveLeader,
    this.isApproveLeaderBy,
    this.isApproveLeaderOn,
    this.isApproveLeaderNote,
    this.isApproveHc,
    this.isApproveHcBy,
    this.isApproveHcOn,
    this.isApproveHcNote,
    this.idOvertime,
    this.companyId,
    this.totalHour,
    this.overtimeType,
    this.description,
    this.report,
    this.isApproveManager,
    this.isApproveManagerOn,
    this.isApproveManagerBy,
    this.approvalManagerStatus,
    this.approvalManagerNote,
    this.isApproveAdmin,
    this.isApproveAdminOn,
    this.isApproveAdminBy,
    this.approvalAdminStatus,
    this.approvalAdminNote,
    this.idReimburse,
    this.uuid,
    this.dateReimburse,
    this.reimburseTypeId,
    this.amount,
    this.isApproveHr,
    this.isApproveHrBy,
    this.isApproveHrOn,
    this.idAbsence,
    this.absenceDate,
    this.checkIn,
    this.checkOut,
    this.checkPoint,
    this.latitude,
    this.longitude,
    this.officeId,
    this.photoIn,
    this.photoOut,
    this.photoCheck,
    this.statusCheckIn,
    this.statusCheckPoint,
    this.statusCheckOut,
    this.checkInRevision,
    this.checkOutRevision,
    this.checkPointRevision,
    this.revisionDescription,
    this.statusRevision,
    this.deleted,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.fullname,
  });

  factory ApprovalModel.fromJson(Map<String, dynamic> json) {
    return ApprovalModel(
      idLeave: json['idLeave'] as int?,
      idReimburse: json['idReimburse'] as int?,
      idOvertime: json['idOvertime'] as int?,
      idAbsence: json['idAbsence'] as int?,
      employeeId: json['employeeId'] as int?,
      amount: json['amount'] as int?,
      absenceDate: json['absenceDate'] != null
          ? DateTime.tryParse(json['absenceDate'])
          : null,
      checkIn:
          json['checkIn'] != null ? DateTime.tryParse(json['checkIn']) : null,
      checkOut:
          json['checkOut'] != null ? DateTime.tryParse(json['checkOut']) : null,
      checkInRevision: json['checkInRevision'] != null
          ? DateTime.parse(json['checkInRevision'])
          : null,
      checkOutRevision: json['checkOutRevision'] != null
          ? DateTime.parse(json['checkOutRevision'])
          : null,
      checkPointRevision: json['checkPointRevision'] != null
          ? DateTime.parse(json['checkPointRevision'])
          : null,
      dateStart: json['dateStart'] != null
          ? DateTime.tryParse(json['dateStart'])
          : null,
      dateEnd:
          json['dateEnd'] != null ? DateTime.tryParse(json['dateEnd']) : null,
      leaveType: json['leaveType'] as String?,
      reason: json['reason'] as String?,
      approvalStatus: json['approvalStatus'] as String?,
      isApprove: json['isApprove'] as int?,
      isApproveBy: json['isApproveBy'] as int?,
      isApproveOn: json['isApproveOn'] != null
          ? DateTime.tryParse(json['isApproveOn'])
          : null,
      attachment: json['attachment'] as String?,
      attachment2: json['attachment2'] as String?,
      attachment3: json['attachment3'] as String?,
      dateReimburse: json['dateReimburse'] != null
          ? DateTime.tryParse(json['dateReimburse'])
          : null,
      status: json['status'] as String?,
      isApproveAtasan: json['isApproveAtasan'] as int?,
      isApproveAtasanBy: json['isApproveAtasanBy'] as int?,
      isApproveAtasanOn: json['isApproveAtasanOn'] != null
          ? DateTime.tryParse(json['isApproveAtasanOn'])
          : null,
      isApproveNote: json['isApproveNote'] as String?,
      isApproveLeader: json['isApproveLeader'] as String?,
      isApproveLeaderBy: json['isApproveLeaderBy'] as int?,
      isApproveLeaderOn: json['isApproveLeaderOn'] != null
          ? DateTime.tryParse(json['isApproveLeaderOn'])
          : null,
      isApproveLeaderNote: json['isApproveLeaderNote'] as String?,
      isApproveHc: json['isApproveHc'] as String?,
      isApproveHcBy: json['isApproveHcBy'] as int?,
      isApproveHcOn: json['isApproveHcOn'] != null
          ? DateTime.tryParse(json['isApproveHcOn'])
          : null,
      isApproveHcNote: json['isApproveHcNote'] as String?,
      companyId: json['companyId'] as int?,
      totalHour: json['totalHour'] as int?,
      overtimeType: json['overtimeType'] as String?,
      description: json['description'] as String?,
      report: json['report'] as String?,
      isApproveManager: json['isApproveManager'] as int?,
      isApproveManagerOn: json['isApproveManagerOn'] != null
          ? DateTime.tryParse(json['isApproveManagerOn'])
          : null,
      isApproveManagerBy: json['isApproveManagerBy'] as int?,
      approvalManagerStatus: json['approvalManagerStatus'] as String?,
      approvalManagerNote: json['approvalManagerNote'] as String?,
      isApproveAdmin: json['isApproveAdmin'] as int?,
      isApproveAdminOn: json['isApproveAdminOn'] != null
          ? DateTime.tryParse(json['isApproveAdminOn'])
          : null,
      isApproveAdminBy: json['isApproveAdminBy'] as int?,
      approvalAdminStatus: json['approvalAdminStatus'] as String?,
      approvalAdminNote: json['approvalAdminNote'] as String?,
      deleted: json['deleted'] as int?,
      createdOn: json['createdOn'] != null
          ? DateTime.tryParse(json['createdOn'])
          : null,
      createdBy: json['createdBy'] as int?,
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.tryParse(json['modifiedOn'])
          : null,
      modifiedBy: json['modifiedBy'] as int?,
      fullname: json['fullname'] as String?,
    );
  }
}

class LeaveModel {
  final int? idLeave;
  final int? employeeId;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final String? leaveType;
  final String? reason;
  final String? approvalStatus;
  final int? isApprove;
  final int? isApproveBy;
  final DateTime? isApproveOn;
  final String? attachment;
  final String? status;
  final String? isApproveAtasan;
  final int? isApproveAtasanBy;
  final DateTime? isApproveAtasanOn;
  final String? isApproveNote;
  final String? isApproveLeader;
  final int? isApproveLeaderBy;
  final DateTime? isApproveLeaderOn;
  final String? isApproveLeaderNote;
  final String? isApproveHc;
  final int? isApproveHcBy;
  final DateTime? isApproveHcOn;
  final String? isApproveHcNote;
  final int? deleted;
  final DateTime? createdOn;
  final int? createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;
  final String? fullname;

  LeaveModel({
    this.idLeave,
    this.employeeId,
    this.dateStart,
    this.dateEnd,
    this.leaveType,
    this.reason,
    this.approvalStatus,
    this.isApprove,
    this.isApproveBy,
    this.isApproveOn,
    this.attachment,
    this.status,
    this.isApproveAtasan,
    this.isApproveAtasanBy,
    this.isApproveAtasanOn,
    this.isApproveNote,
    this.isApproveLeader,
    this.isApproveLeaderBy,
    this.isApproveLeaderOn,
    this.isApproveLeaderNote,
    this.isApproveHc,
    this.isApproveHcBy,
    this.isApproveHcOn,
    this.isApproveHcNote,
    this.deleted,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.fullname,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      idLeave: json['idLeave'] as int?,
      employeeId: json['employeeId'] as int?,
      dateStart: DateTime.parse(json['dateStart']),
      dateEnd: DateTime.parse(json['dateEnd']),
      leaveType: json['leaveType'] as String?,
      reason: json['reason'] as String?,
      approvalStatus: json['approvalStatus'] as String?,
      isApprove: json['isApprove'] ?? 0, // Default ke 0 jika null
      isApproveBy: json['isApproveBy'] ?? 0, // Default ke 0 jika null
      isApproveOn: json['isApproveOn'] != null
          ? DateTime.tryParse(json['isApproveOn'])
          : null,
      attachment: json['attachment'],
      status: json['status'] as String?,
      isApproveAtasan: json['isApproveAtasan'] as String?,
      isApproveAtasanBy: json['isApproveAtasanBy'] as int?,
      isApproveAtasanOn: json['isApproveAtasanOn'] != null
          ? DateTime.tryParse(json['isApproveAtasanOn'])
          : null,
      isApproveNote: json['isApproveNote'] as String?,
      isApproveLeader: json['isApproveLeader'] as String?,
      isApproveLeaderBy: json['isApproveLeaderBy'] as int?,
      isApproveLeaderOn: json['isApproveLeaderOn'] != null
          ? DateTime.tryParse(json['isApproveLeaderOn'])
          : null,
      isApproveLeaderNote: json['isApproveLeaderNote'] as String?,
      isApproveHc: json['isApproveHc'] as String?,
      isApproveHcBy: json['isApproveHcBy'] as int?,
      isApproveHcOn: json['isApproveHcOn'] != null
          ? DateTime.tryParse(json['isApproveHcOn'])
          : null,
      isApproveHcNote: json['isApproveHcNote'] as String?,
      deleted: json['deleted'] as int,
      createdOn: DateTime.parse(json['createdOn']),
      createdBy: json['createdBy'] as int,
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.tryParse(json['modifiedOn'])
          : null,
      modifiedBy: json['modifiedBy'] as int?,
      fullname: json['fullname'] as String?,
    );
  }
}

class OvertimeModel {
  final int? idOvertime;
  final int? companyId;
  final int? employeeId;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final int? totalHour;
  final String? overtimeType;
  final String? description;
  final String? report;
  final String? status;
  final String? attachment;
  final int? isApprove;
  final DateTime? isApproveOn;
  final int? isApproveBy;
  final String? approvalStatus;
  final String? approvalNote;
  final int? isApproveManager;
  final DateTime? isApproveManagerOn;
  final int? isApproveManagerBy;
  final String? approvalManagerStatus;
  final String? approvalManagerNote;
  final int? isApproveAdmin;
  final DateTime? isApproveAdminOn;
  final int? isApproveAdminBy;
  final String? approvalAdminStatus;
  final String? approvalAdminNote;
  final int? deleted;
  final DateTime? createdOn;
  final int? createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;
  final String? fullname;

  OvertimeModel({
    this.idOvertime,
    this.companyId,
    this.employeeId,
    this.dateStart,
    this.dateEnd,
    this.totalHour,
    this.overtimeType,
    this.description,
    this.report,
    this.status,
    this.attachment,
    this.isApprove,
    this.isApproveOn,
    this.isApproveBy,
    this.approvalStatus,
    this.approvalNote,
    this.isApproveManager,
    this.isApproveManagerOn,
    this.isApproveManagerBy,
    this.approvalManagerStatus,
    this.approvalManagerNote,
    this.isApproveAdmin,
    this.isApproveAdminOn,
    this.isApproveAdminBy,
    this.approvalAdminStatus,
    this.approvalAdminNote,
    this.deleted,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.fullname,
  });

  factory OvertimeModel.fromJson(Map<String, dynamic> json) {
    return OvertimeModel(
      idOvertime: json['idOvertime'] as int?,
      companyId: json['companyId'] as int?,
      employeeId: json['employeeId'] as int?,
      dateStart: DateTime.parse(json['dateStart']),
      dateEnd: DateTime.parse(json['dateEnd']),
      totalHour: json['totalHour'] as int?,
      overtimeType: json['overtimeType'] as String?,
      description: json['description'] as String?,
      report: json['report'] as String?,
      status: json['status'] as String?,
      attachment: json['attachment'] as String?,
      isApprove: json['isApprove'] ?? 0, // Default ke 0 jika null
      isApproveOn: json['isApproveOn'] != null
          ? DateTime.tryParse(json['isApproveOn'])
          : null,
      isApproveBy: json['isApproveBy'] ?? 0, // Default ke 0 jika null
      approvalStatus: json['approvalStatus'] as String?,
      approvalNote: json['approvalNote'] as String?,
      isApproveManager: json['isApproveManager'] ?? 0, // Default ke 0 jika null
      isApproveManagerOn: json['isApproveManagerOn'] != null
          ? DateTime.tryParse(json['isApproveManagerOn'])
          : null,
      isApproveManagerBy:
          json['isApproveManagerBy'] ?? 0, // Default ke 0 jika null
      approvalManagerStatus: json['approvalManagerStatus'] as String?,
      approvalManagerNote: json['approvalManagerNote'] as String?,
      isApproveAdmin: json['isApproveAdmin'] ?? 0, // Default ke 0 jika null
      isApproveAdminOn: json['isApproveAdminOn'] != null
          ? DateTime.tryParse(json['isApproveAdminOn'])
          : null,
      isApproveAdminBy: json['isApproveAdminBy'] ?? 0, // Default ke 0 jika null
      approvalAdminStatus: json['approvalAdminStatus'] as String?,
      approvalAdminNote: json['approvalAdminNote'] as String?,
      deleted: json['deleted'] as int?,
      createdOn: DateTime.parse(json['createdOn']),
      createdBy: json['createdBy'] as int?,
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.tryParse(json['modifiedOn'])
          : null,
      modifiedBy: json['modifiedBy'] as int?,
      fullname: json['fullname'] as String?,
    );
  }
}

class ReimbursementModel {
  final int? idReimburse;
  final String? uuid;
  final int? companyId;
  final int? employeeId;
  final DateTime? dateReimburse;
  final int? reimburseTypeId;
  final int? amount;
  final String? description;
  final String? status;
  final int? isApproveAtasan;
  final int? isApproveAtasanBy;
  final DateTime? isApproveAtasanOn;
  final int? isApproveHr;
  final int? isApproveHrBy;
  final DateTime? isApproveHrOn;
  final String? attachment;
  final int? deleted;
  final DateTime? createdOn;
  final int? createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;
  final String? fullname;

  ReimbursementModel({
    this.idReimburse,
    this.uuid,
    this.companyId,
    this.employeeId,
    this.dateReimburse,
    this.reimburseTypeId,
    this.amount,
    this.description,
    this.status,
    this.isApproveAtasan,
    this.isApproveAtasanBy,
    this.isApproveAtasanOn,
    this.isApproveHr,
    this.isApproveHrBy,
    this.isApproveHrOn,
    this.attachment,
    this.deleted,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.fullname,
  });

  factory ReimbursementModel.fromJson(Map<String, dynamic> json) {
    return ReimbursementModel(
      idReimburse: json['idReimburse'] as int?,
      uuid: json['uuid'] as String?,
      companyId: json['companyId'] as int?,
      employeeId: json['employeeId'] as int?,
      dateReimburse: DateTime.parse(json['dateReimburse']),
      reimburseTypeId: json['reimburseTypeId'] as int?,
      amount: json['amount'] as int?,
      description: json['description'] as String?,
      status: json['status'] as String?,
      isApproveAtasan: json['isApproveAtasan'] ?? 0, // Default ke 0 jika null
      isApproveAtasanBy: json['isApproveAtasanBy'] as int?,
      isApproveAtasanOn: json['isApproveAtasanOn'] != null
          ? DateTime.tryParse(json['isApproveAtasanOn'])
          : null,
      isApproveHr: json['isApproveHr'] ?? 0, // Default ke 0 jika null
      isApproveHrBy: json['isApproveHrBy'] as int?,
      isApproveHrOn: json['isApproveHrOn'] != null
          ? DateTime.tryParse(json['isApproveHrOn'])
          : null,
      attachment: json['attachment'] as String?,
      deleted: json['deleted'] as int?,
      createdOn: DateTime.parse(json['createdOn']),
      createdBy: json['createdBy'] as int?,
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.tryParse(json['modifiedOn'])
          : null,
      modifiedBy: json['modifiedBy'] as int?,
      fullname: json['fullname'] as String?,
    );
  }
}

class AbsenceModel {
  final int? idAbsence;
  final int? employeeId;
  final DateTime? absenceDate;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final DateTime? checkPoint;
  final String? latitude;
  final String? longitude;
  final int? officeId;
  final String? photoIn;
  final String? photoOut;
  final String? photoCheck;
  final String? status;
  final String? statusCheckIn;
  final String? statusCheckPoint;
  final String? statusCheckOut;
  final DateTime? checkInRevision;
  final DateTime? checkOutRevision;
  final DateTime? checkPointRevision;
  final String? revisionDescription;
  final String? statusRevision;
  final int? deleted;
  final DateTime? createdOn;
  final int? createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;
  final String? fullname;

  AbsenceModel({
    this.idAbsence,
    this.employeeId,
    this.absenceDate,
    this.checkIn,
    this.checkOut,
    this.checkPoint,
    this.latitude,
    this.longitude,
    this.officeId,
    this.photoIn,
    this.photoOut,
    this.photoCheck,
    this.status,
    this.statusCheckIn,
    this.statusCheckPoint,
    this.statusCheckOut,
    this.checkInRevision,
    this.checkOutRevision,
    this.checkPointRevision,
    this.revisionDescription,
    this.statusRevision,
    this.deleted,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
    this.fullname,
  });

  factory AbsenceModel.fromJson(Map<String, dynamic> json) {
    return AbsenceModel(
      idAbsence: json['idAbsence'] as int?,
      employeeId: json['employeeId'] as int?,
      absenceDate: DateTime.parse(json['absenceDate']),
      checkIn: DateTime.parse(json['checkIn']),
      checkOut: DateTime.parse(json['checkOut']),
      checkPoint: json['checkPoint'] != null
          ? DateTime.parse(json['checkPoint'])
          : null,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
      officeId: json['officeId'] as int?,
      photoIn: json['photoIn'] as String?,
      photoOut: json['photoOut'] as String?,
      photoCheck: json['photoCheck'] as String?,
      status: json['status'] as String?,
      statusCheckIn: json['statusCheckIn'] as String?,
      statusCheckPoint: json['statusCheckPoint'] as String?,
      statusCheckOut: json['statusCheckOut'] as String?,
      checkInRevision: json['checkInRevision'] != null
          ? DateTime.parse(json['checkPoint'])
          : null,
      checkOutRevision: json['checkOutRevision'] != null
          ? DateTime.parse(json['checkOutRevision'])
          : null,
      checkPointRevision: json['checkPointRevision'] != null
          ? DateTime.parse(json['checkPointRevision'])
          : null,
      revisionDescription: json['revisionDescription'] as String?,
      statusRevision: json['statusRevision'] as String?,
      deleted: json['deleted'] as int?,
      createdOn: DateTime.parse(json['createdOn']),
      createdBy: json['createdBy'] as int?,
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.parse(json['modifiedOn'])
          : null,
      modifiedBy: json['modifiedBy'] as int?,
      fullname: json['fullname'] as String?,
    );
  }
}
