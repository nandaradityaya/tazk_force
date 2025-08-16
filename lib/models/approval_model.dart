class ApprovalModel {
  final int? idApproval;
  final String? module;
  final int? referenceId;
  final String? fullname;
  final DateTime? createdOn;

  ApprovalModel({
    this.idApproval,
    this.module,
    this.referenceId,
    this.fullname,
    this.createdOn,
  });

  Map<String, dynamic> toJson() {
    return {
      "idApproval": idApproval,
      "module": module,
      "referenceId": referenceId,
      "fullname": fullname,
      "createdOn": createdOn?.toIso8601String(),
    };
  }

  factory ApprovalModel.fromJson(Map<String, dynamic> json) {
    return ApprovalModel(
      idApproval: json['idApproval'] as int?,
      module: json['module'] as String?,
      referenceId: json['referenceId'] as int?,
      fullname: json['fullname'] as String?,
      createdOn: json['createdOn'] != null
          ? DateTime.tryParse(json['createdOn'] as String) // Safe parsing
          : null,
    );
  }

  List<Object?> get props => [
        idApproval,
        module,
        referenceId,
        fullname,
        createdOn,
      ];
}
