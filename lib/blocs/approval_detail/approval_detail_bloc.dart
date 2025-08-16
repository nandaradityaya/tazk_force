import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/approval_detail_model.dart';
import 'package:tazk_force/services/approval_detail_service.dart';

part 'approval_detail_event.dart';
part 'approval_detail_state.dart';

class ApprovalDetailBloc
    extends Bloc<ApprovalDetailEvent, ApprovalDetailState> {
  final ApprovalDetailService approvalDetailService;

  ApprovalDetailBloc(this.approvalDetailService)
      : super(ApprovalDetailInitial()) {
    on<FetchApprovalDetail>((event, emit) async {
      emit(ApprovalDetailLoading());
      try {
        final approvalDetail =
            await approvalDetailService.fetchApprovalDetail(event.idApproval);
        emit(ApprovalDetailSuccess(approvalDetail));
      } catch (e) {
        emit(ApprovalDetailFailure(e.toString()));
      }
    });

    on<ApproveApproval>((event, emit) async {
      emit(ApprovalDetailLoading());
      try {
        final success = await approvalDetailService.approveOrRejectApproval(
            event.idApproval, 1, event.note); // 1 for approve
        if (success) {
          emit(ApprovalDetailApproved());
        } else {
          emit(ApprovalDetailFailure('Failed to approve'));
        }
      } catch (e) {
        emit(ApprovalDetailFailure(e.toString()));
      }
    });

    on<RejectApproval>((event, emit) async {
      emit(ApprovalDetailLoading());
      try {
        final success = await approvalDetailService.approveOrRejectApproval(
            event.idApproval, 2, event.note); // 2 for reject
        if (success) {
          emit(ApprovalDetailRejected());
        } else {
          emit(ApprovalDetailFailure('Failed to reject'));
        }
      } catch (e) {
        emit(ApprovalDetailFailure(e.toString()));
      }
    });
  }
}
