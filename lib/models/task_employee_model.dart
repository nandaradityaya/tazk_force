class TaskEmployeeModel {
  final int idTaskEmployee;
  final int taskActivityId;
  final int employeeId;
  final String name;
  final String description;
  final String timeStart;
  final String timeEnd;
  final String? activityTime;
  final String status;
  final String? createdBy;
  final String evidence;

  TaskEmployeeModel({
    required this.idTaskEmployee,
    required this.taskActivityId,
    required this.employeeId,
    required this.name,
    required this.description,
    required this.timeStart,
    required this.timeEnd,
    this.activityTime,
    required this.status,
    required this.createdBy,
    required this.evidence,
  });

  factory TaskEmployeeModel.fromJson(Map<String, dynamic> json) {
    return TaskEmployeeModel(
      idTaskEmployee: json['idTaskEmployee'],
      taskActivityId: json['taskActivityId'],
      employeeId: json['employeeId'],
      name: json['name'],
      description: json['description'],
      timeStart: json['timeStart'], // Biarkan apa adanya
      timeEnd: json['timeEnd'], // Biarkan apa adanya
      activityTime: json['activityTime'],
      status: json['status'],
      createdBy: json['createdBy'], // Field baru dari API
      evidence: json['evidence'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taskActivityId': taskActivityId,
      'employeeId': employeeId,
      'name': name,
      'description': description,
      'timeStart': timeStart,
      'timeEnd': timeEnd,
      'activityTime': activityTime,
      'status': status,
      'evidence': evidence,
      'createdBy': createdBy, // Field baru untuk POST
    };
  }
}
