part of 'dashboard_bloc.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object> get props => [];
}

final class DashboardInitial extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardFailed extends DashboardState {
  final String e;
  const DashboardFailed(this.e);

  @override
  List<Object> get props => [e];
}

class DashboardSuccess extends DashboardState {
  final DashboardModel dashboard; // Hanya satu objek DashboardModel
  const DashboardSuccess(this.dashboard);

  @override
  List<Object> get props => [dashboard];
}
