class WorkOrderComment {
  final int? workorderId;
  final String? comment;
  final String? attachment; // Nullable
  final int? employeeId;
  final DateTime? commentDate; // Nullable
  final String? firstname;
  final String? lastname;

  WorkOrderComment({
    this.workorderId,
    this.comment,
    this.attachment,
    this.employeeId,
    this.commentDate,
    this.firstname,
    this.lastname,
  });

  Map<String, dynamic> toJson() {
    return {
      "workorderId": workorderId,
      "comment": comment,
      "attachment": attachment,
      "employeeId": employeeId,
      "commentDate": commentDate?.toIso8601String(), // Safe null check
      "firstname": firstname,
      "lastname": lastname,
    };
  }

  factory WorkOrderComment.fromJson(Map<String, dynamic> json) {
    return WorkOrderComment(
      workorderId: json['workorderId'] as int?,
      comment: json['comment'] as String?, // Nullable String
      attachment: json['attachment'] != null
          ? json['attachment'] as String?
          : null, // Nullable String
      employeeId: json['employeeId'] as int?,
      commentDate: json['commentDate'] != null
          ? DateTime.tryParse(json['commentDate'] as String) // Safe parsing
          : null,
      firstname: json['firstname'] as String?,
      lastname: json['lastname'] as String?,
    );
  }
}
