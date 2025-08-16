import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/approval_level_model.dart';
import 'package:tazk_force/services/approval_service.dart';

part 'approval_level_event.dart';
part 'approval_level_state.dart';

class ApprovalLevelBloc extends Bloc<ApprovalLevelEvent, ApprovalLevelState> {
  final ApprovalService approvalService;

  ApprovalLevelBloc(this.approvalService) : super(ApprovalLevelInitial()) {
    on<FetchApprovalLevel>((event, emit) async {
      emit(ApprovalLoading());
      try {
        final approvals =
            await approvalService.fetchApprovalLevel(event.type, event.id);
        emit(ApprovalSuccess(approvals));
      } catch (e) {
        emit(ApprovalFailure(e.toString()));
      }
    });
  }
}
