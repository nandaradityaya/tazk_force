part of 'employee_bloc.dart';

sealed class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object> get props => [];
}

class EmployeeGet extends EmployeeEvent {}

class FetchEmployees extends EmployeeEvent {
  final int officeId;
  const FetchEmployees(this.officeId);
}

class UpdateProfilePhoto extends EmployeeEvent {
  final int idEmployee;
  final File profilePhoto;

  const UpdateProfilePhoto(this.idEmployee, this.profilePhoto);

  @override
  List<Object> get props => [idEmployee, profilePhoto];
}

class UpdateEmployeeProfile extends EmployeeEvent {
  final EmployeeProfileModel employee;

  const UpdateEmployeeProfile(this.employee);

  @override
  List<Object> get props => [employee];
}
