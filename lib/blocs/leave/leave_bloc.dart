import 'package:bloc/bloc.dart';
import 'package:tazk_force/blocs/leave/leave_event.dart';
import 'package:tazk_force/blocs/leave/leave_state.dart';
import 'package:tazk_force/services/leave_service.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final LeaveService leaveService;

  LeaveBloc(this.leaveService) : super(LeaveInitial()) {
    // Handle FetchLeaves event
    on<FetchLeaves>((event, emit) async {
      try {
        emit(LeaveLoading());
        final leaves = await leaveService.getLeaves(); // List of leaves
        if (leaves == null) {
          emit(const LeaveFailed("No Leave Request"));
        } else {
          emit(LeaveSuccess(leaves));
        }
      } catch (e) {
        emit(LeaveFailed(e.toString()));
      }
    });

    // Handle SubmitLeave event
    on<SubmitLeave>((event, emit) async {
      try {
        emit(LeaveLoading());
        final leave = await leaveService.submitLeave(event.leave, event.file);
        emit(
            LeaveApplied()); // Mengembalikan data leave yang baru saja diajukan
      } catch (e) {
        emit(LeaveFailed(e.toString()));
      }
    });

    on<ApproveLeave>((event, emit) async {
      try {
        emit(LeaveLoading());
        await leaveService.approveLeave(event.idLeave);
        emit(const LeaveApproved("Leave approved successfully!"));
      } catch (e) {
        emit(LeaveFailed(e.toString()));
      }
    });

    on<RejectLeave>((event, emit) async {
      try {
        emit(LeaveLoading());
        await leaveService.rejectLeave(event.idLeave);
        emit(const LeaveRejected("Leave rejected successfully!"));
      } catch (e) {
        emit(LeaveFailed(e.toString()));
      }
    });
  }
}
