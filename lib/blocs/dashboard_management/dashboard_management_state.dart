part of 'dashboard_management_bloc.dart';

sealed class DashboardManagementState extends Equatable {
  const DashboardManagementState();

  @override
  List<Object> get props => [];
}

final class DashboardManagementInitial extends DashboardManagementState {}

class DashboardManagementLoading extends DashboardManagementState {}

class DashboardManagementSuccess extends DashboardManagementState {
  final DashboardManagementModel dashboard;
  const DashboardManagementSuccess(this.dashboard);
}

class DashboardManagementFailure extends DashboardManagementState {
  final String error;
  const DashboardManagementFailure(this.error);
}
