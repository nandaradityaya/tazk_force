import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/dashboard_model.dart';
import 'package:tazk_force/services/dashboard_service.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(DashboardInitial()) {
    on<FetchDashboards>((event, emit) async {
      emit(DashboardLoading());
      try {
        final dashboard =
            await DashboardService().fetchDashboardData(event.idEmployee);
        // print(
        //     "Dashboard data fetched successfully: ${dashboard.countApproval}");
        emit(DashboardSuccess(
            dashboard)); // Kirim objek DashboardModel, bukan List
      } catch (e) {
        // print("Failed to fetch dashboard data: $e");
        emit(DashboardFailed(e.toString()));
      }
    });
  }
}
