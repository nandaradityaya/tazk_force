import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/employee_service.dart';

part 'employee_event.dart';
part 'employee_state.dart';

class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  EmployeeBloc() : super(EmployeeInitial()) {
    on<EmployeeEvent>((event, emit) async {
      if (event is EmployeeGet) {
        try {
          emit(EmployeeLoading());

          final employee = await EmployeeService().getEmployee();

          emit(EmployeeSuccess(employee));
        } catch (e) {
          emit(EmployeeFailed(e.toString()));
        }
      }
    });

    on<FetchEmployees>((event, emit) async {
      emit(EmployeeLoading());
      try {
        final employees =
            await EmployeeService().fetchEmployeesByOfficeId(event.officeId);
        emit(EmployeeSuccess(employees));
      } catch (e) {
        emit(EmployeeFailed(e.toString()));
      }
    });

    on<UpdateProfilePhoto>((event, emit) async {
      // print("Event UpdateProfilePhoto received"); // Tambahkan log di sini
      emit(EmployeeLoading());
      try {
        await EmployeeService()
            .updateProfilePhoto(event.idEmployee, event.profilePhoto);
        emit(const EmployeeSuccess([]));
        // print("State updated to EmployeeSuccess");
      } catch (e) {
        emit(EmployeeFailed(e.toString()));
        // print("State updated to EmployeeFailed: $e");
      }
    });

    // Handle the UpdateProfile event
    on<UpdateEmployeeProfile>((event, emit) async {
      // print(
      //     "UpdateEmployeeProfile event triggered"); // Debugging print statement
      try {
        emit(EmployeeLoading());
        await EmployeeService().updateEmployeeProfile(event.employee);
        emit(EmployeeUpdatedSuccess(
            [event.employee])); // Update the employee list after the update
      } catch (e) {
        emit(EmployeeFailed(e.toString()));
        // print("Error updating profile: $e"); // Debugging error message
      }
    });
  }
}
