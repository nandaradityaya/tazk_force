import 'package:bloc/bloc.dart';
import 'package:tazk_force/blocs/task/task_event.dart';
import 'package:tazk_force/blocs/task/task_state.dart';
import 'package:tazk_force/services/task_service.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskService taskService;

  TaskBloc(this.taskService) : super(TaskInitial()) {
    on<FetchTasks>((event, emit) async {
      try {
        emit(TaskLoading());
        final tasks = await taskService.getTasks();
        emit(TaskSuccess(tasks));
      } catch (e) {
        emit(TaskFailed(e.toString()));
      }
    });

    on<PostTaskEmployee>((event, emit) async {
      try {
        // print('Menerima event PostTaskEmployee: ${event.taskEmployee.name}');
        emit(TaskLoading());
        await taskService.postTaskEmployee(event.taskEmployee, event.file);
        emit(TaskEmployeePosted());
        // print('Task employee berhasil di-post');
      } catch (e) {
        // print('Error saat posting task employee: $e');
        emit(TaskFailed(e.toString()));
      }
    });

    // New handler for updating task employee
    on<UpdateTaskEmployee>((event, emit) async {
      try {
        emit(TaskLoading());
        await taskService.updateTaskEmployee(
            event.id, event.taskEmployee, event.file);
        emit(TaskEmployeePosted()); // Emit success state
      } catch (e) {
        emit(TaskFailed(e.toString()));
      }
    });
  }
}
