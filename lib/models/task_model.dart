import 'package:equatable/equatable.dart';

class TaskModel extends Equatable {
  final int? idTaskEmployee;
  final int taskActivityId;
  final int employeeId;
  final String name;
  final String description;
  final String timeStart;
  final String timeEnd;
  final String activityTime;
  final String status;
  final String? evidence;

  TaskModel({
    this.idTaskEmployee,
    required this.taskActivityId,
    required this.employeeId,
    required this.name,
    this.description = '',
    required this.timeStart,
    required this.timeEnd,
    required this.activityTime,
    this.status = 'incompleted',
    this.evidence,
  });

  // Tambahkan metode copyWith
  TaskModel copyWith({
    int? idTaskEmployee,
    int? taskActivityId,
    int? employeeId,
    String? name,
    String? description,
    String? timeStart,
    String? timeEnd,
    String? activityTime,
    String? status,
    String? evidence,
  }) {
    return TaskModel(
      idTaskEmployee: idTaskEmployee ?? this.idTaskEmployee,
      taskActivityId: taskActivityId ?? this.taskActivityId,
      employeeId: employeeId ?? this.employeeId,
      name: name ?? this.name,
      description: description ?? this.description,
      timeStart: timeStart ?? this.timeStart,
      timeEnd: timeEnd ?? this.timeEnd,
      activityTime: activityTime ?? this.activityTime,
      status: status ?? this.status,
      evidence: evidence ?? this.evidence,
    );
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      idTaskEmployee: json['idTaskEmployee'] as int?,
      taskActivityId: json['taskActivityId'] as int,
      employeeId: json['employeeId'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      timeStart: json['timeStart'] as String,
      timeEnd: json['timeEnd'] as String,
      activityTime: json['activityTime'] as String,
      status: json['status'] as String? ?? 'incompleted',
      evidence: json['evidence'] as String?,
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
    };
  }

  @override
  List<Object?> get props => [
        idTaskEmployee,
        taskActivityId,
        employeeId,
        name,
        description,
        timeStart,
        timeEnd,
        activityTime,
        status,
        evidence,
      ];
}
