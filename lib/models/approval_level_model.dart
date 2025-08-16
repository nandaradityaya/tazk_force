class ApprovalLevelModel {
  final String? isApprove;
  final String? fullname;
  final DateTime? isApproveOn;
  final String? isApproveNote;

  ApprovalLevelModel({
    this.isApprove,
    this.fullname,
    this.isApproveOn,
    this.isApproveNote,
  });

  factory ApprovalLevelModel.fromJson(Map<String, dynamic> json) {
    return ApprovalLevelModel(
      isApprove: json['isApprove'] as String?,
      fullname: json['fullname'] as String?,
      isApproveOn: json['isApproveOn'] != null
          ? DateTime.tryParse(json['isApproveOn'])
          : null,
      isApproveNote: json['isApproveNote'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isApprove': isApprove,
      'fullname': fullname,
      'isApproveOn': isApproveOn,
      'isApproveNote': isApproveNote,
    };
  }
}
