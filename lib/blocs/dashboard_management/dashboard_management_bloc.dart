import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/dashboard_management_model.dart';
import 'package:tazk_force/services/dashboard_service.dart';

part 'dashboard_management_event.dart';
part 'dashboard_management_state.dart';

class DashboardManagementBloc
    extends Bloc<DashboardManagementEvent, DashboardManagementState> {
  final DashboardService dashboardService;

  DashboardManagementBloc(this.dashboardService)
      : super(DashboardManagementInitial()) {
    on<FetchDashboardData>((event, emit) async {
      emit(DashboardManagementLoading());
      try {
        final dashboardData =
            await dashboardService.fetchDashboardManegementData(event.date);
        emit(DashboardManagementSuccess(dashboardData));
      } catch (e) {
        emit(DashboardManagementFailure(e.toString()));
      }
    });
  }
}
