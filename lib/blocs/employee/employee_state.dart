part of 'employee_bloc.dart';

sealed class EmployeeState extends Equatable {
  const EmployeeState();

  @override
  List<Object> get props => [];
}

final class EmployeeInitial extends EmployeeState {}

final class EmployeeLoading extends EmployeeState {}

final class EmployeeFailed extends EmployeeState {
  final String e;
  const EmployeeFailed(this.e);

  @override
  List<Object> get props => [e];
}

class EmployeeSuccess extends EmployeeState {
  final List<EmployeeModel> employees;
  const EmployeeSuccess(this.employees);
  @override
  List<Object> get props => [employees];

  EmployeeModel? get employee => null;
}

class EmployeeUpdatedSuccess extends EmployeeState {
  final List<EmployeeProfileModel> employees;
  const EmployeeUpdatedSuccess(this.employees);
  @override
  List<Object> get props => [employees];

  EmployeeProfileModel? get employee => null;
}
