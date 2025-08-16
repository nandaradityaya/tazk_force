import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:tazk_force/models/work_order_comment_model.dart';
import 'package:tazk_force/models/work_order_model.dart';
import 'package:tazk_force/models/work_order_participant_model.dart';
import 'package:tazk_force/services/work_order_service.dart';

part 'work_order_event.dart';
part 'work_order_state.dart';

class WorkOrderBloc extends Bloc<WorkOrderEvent, WorkOrderState> {
  final WorkOrderService workOrderService;
  WorkOrderBloc(this.workOrderService) : super(WorkOrderInitial()) {
    on<FetchWorkOrders>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        final workorders = await workOrderService.fetchWorkOrders();
        emit(WorkOrderSuccess(workorders));
      } catch (e) {
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<CreateWorkOrder>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        await workOrderService.createWorkOrder(event.workOrderData);
        emit(WorkOrderProgressUpdated()); // Emit state setelah berhasil
      } catch (e) {
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<UpdateWorkOrderProgress>((event, emit) async {
      try {
        await workOrderService.updateWorkOrderProgress(
            event.idWorkorder, event.realisasi);
        emit(WorkOrderProgressUpdated());
        // Optionally trigger to refetch or update workorders after progress update
      } catch (e) {
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<AddWorkOrderComment>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        await WorkOrderService().addComment(event.comment, event.file);
        emit(WorkOrderProgressUpdated());
      } catch (e) {
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<FetchWorkOrderComments>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        final workorderComments =
            await workOrderService.fetchWorkOrderComments();
        emit(WorkOrderCommentSuccess(workorderComments));
      } catch (e) {
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<AssignWorkOrder>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        await workOrderService.assignWorkOrder(event.assignWorkOrderData);
        emit(WorkOrderProgressUpdated()); // Emit state setelah berhasil
      } catch (e) {
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<FetchParticipant>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        final workordersParticipant =
            await WorkOrderService().fetchParticipant(event.idWorkorder);
        // print(
        //     "Participant fetched successfully: ${workordersParticipant.length} members");
        emit(WorkOrderParticipantSuccess(workordersParticipant));
      } catch (e) {
        // print("Failed to fetch teams: $e");
        emit(WorkOrderFailure(e.toString()));
      }
    });

    on<UpdateWorkOrder>((event, emit) async {
      emit(WorkOrderLoading());
      try {
        // Proses update workorder
        await WorkOrderService().updateWorkOrder(event.workorder);
        emit(WorkOrderUpdatedSuccess(
            event.workorder)); // Emit dengan data yang diupdate
      } catch (e) {
        // print("Failed to update workorder: $e");
        emit(WorkOrderUpdateFailure(e.toString()));
      }
    });
  }
}
