import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:tazk_force/models/task_model.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object> get props => [];
}

class FetchTasks extends TaskEvent {} // Event for fetching tasks

class PostTaskEmployee extends TaskEvent {
  final TaskModel taskEmployee;
  final File? file; // Ubah menjadi File evidence yang akan diupload

  const PostTaskEmployee(this.taskEmployee, this.file);

  @override
  List<Object> get props =>
      [taskEmployee, file!]; // ubah ke Object? agar file bisa bernilai null
}

// New Event for updating Task Employee
class UpdateTaskEmployee extends TaskEvent {
  final int id;
  final TaskModel taskEmployee;
  final File? file;

  const UpdateTaskEmployee(this.id, this.taskEmployee, this.file);

  @override
  List<Object> get props => [id, taskEmployee, file ?? ''];
}
