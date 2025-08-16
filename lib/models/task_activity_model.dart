class TaskActivityModel {
  final int idTaskActivity;
  final int taskMasterId;
  final String name;
  final String timeStart;
  final String timeEnd;

  TaskActivityModel({
    required this.idTaskActivity,
    required this.taskMasterId,
    required this.name,
    required this.timeStart,
    required this.timeEnd,
  });

  factory TaskActivityModel.fromJson(Map<String, dynamic> json) {
    return TaskActivityModel(
      idTaskActivity: json['idTaskActivity'],
      taskMasterId: json['taskMasterId'],
      name: json['name'],
      timeStart: json['timeStart'],
      timeEnd: json['timeEnd'],
    );
  }
}
