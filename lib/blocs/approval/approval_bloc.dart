import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/approval_model.dart';
import 'package:tazk_force/services/approval_service.dart';

part 'approval_event.dart';
part 'approval_state.dart';

class ApprovalBloc extends Bloc<ApprovalEvent, ApprovalState> {
  ApprovalBloc() : super(ApprovalInitial()) {
    on<ApprovalEvent>((event, emit) async {
      emit(ApprovalLoading());
      try {
        final approvals = await ApprovalService().fetchApprovals();
        emit(ApprovalSuccess(approvals));
      } catch (e) {
        emit(ApprovalFailure(e.toString()));
      }
    });
  }
}
