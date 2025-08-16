part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object> get props => [];
}

class DashboardGet extends DashboardEvent {}

class FetchDashboards extends DashboardEvent {
  final int idEmployee;
  const FetchDashboards(this.idEmployee);
}
