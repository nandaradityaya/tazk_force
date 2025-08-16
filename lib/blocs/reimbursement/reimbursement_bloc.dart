import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:tazk_force/models/reimbursement_model.dart';
import 'package:tazk_force/services/reimbursement_service.dart';

part 'reimbursement_event.dart';
part 'reimbursement_state.dart';

class ReimbursementBloc extends Bloc<ReimbursementEvent, ReimbursementState> {
  ReimbursementBloc() : super(ReimbursementInitial()) {
    on<ReimbursementEvent>((event, emit) async {
      emit(ReimbursementLoading());
      try {
        final reimbursements =
            await ReimbursementService().fetchReimbursement();
        emit(ReimbursementSuccess(reimbursements));
      } catch (e) {
        // print("Failed to fetch reimbursements: $e");
        emit(ReimbursementFailed(e.toString()));
      }
    });

    on<ReimbursementCreate>((event, emit) async {
      emit(ReimbursementLoading());
      try {
        final success = await ReimbursementService().createReimbursement(
          dateReimburse: event.dateReimburse,
          reimburseTypeId: event.reimburseTypeId,
          amount: event.amount,
          description: event.description,
          attachment: event.attachment,
          attachment2: event.attachment2,
          attachment3: event.attachment3,
        );
        if (success) {
          emit(const ReimbursementCreated());
        } else {
          emit(const ReimbursementFailed('Failed to create reimbursement'));
        }
      } catch (e) {
        emit(ReimbursementFailed(e.toString()));
      }
    });
  }
}
