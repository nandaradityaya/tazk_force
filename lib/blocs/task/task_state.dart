import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/task_model.dart';

sealed class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskSuccess extends TaskState {
  final List<TaskModel> tasks;

  const TaskSuccess(this.tasks);

  @override
  List<Object> get props => [tasks];
}

class TaskFailed extends TaskState {
  final String error;

  const TaskFailed(this.error);

  @override
  List<Object> get props => [error];
}

class TaskEmployeePosted extends TaskState {}
