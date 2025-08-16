part of 'dashboard_management_bloc.dart';

sealed class DashboardManagementEvent extends Equatable {
  const DashboardManagementEvent();

  @override
  List<Object> get props => [];
}

class FetchDashboardData extends DashboardManagementEvent {
  final String date;
  const FetchDashboardData(this.date);
}
