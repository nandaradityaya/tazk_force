part of 'work_order_bloc.dart';

sealed class WorkOrderEvent extends Equatable {
  const WorkOrderEvent();

  @override
  List<Object> get props => [];
}

class FetchWorkOrders extends WorkOrderEvent {}

class CreateWorkOrder extends WorkOrderEvent {
  final Map<String, dynamic> workOrderData;

  const CreateWorkOrder(this.workOrderData);

  @override
  List<Object> get props => [workOrderData];
}

class UpdateWorkOrderProgress extends WorkOrderEvent {
  final int idWorkorder;
  final int realisasi;

  const UpdateWorkOrderProgress(
      {required this.idWorkorder, required this.realisasi});

  @override
  List<Object> get props => [idWorkorder, realisasi];
}

class FetchWorkOrderComments extends WorkOrderEvent {}

class AddWorkOrderComment extends WorkOrderEvent {
  final WorkOrderComment comment;
  final PlatformFile? file;

  const AddWorkOrderComment(this.comment, this.file);

  @override
  List<Object> get props => [comment, file!];
}

class AssignWorkOrder extends WorkOrderEvent {
  final Map<String, dynamic> assignWorkOrderData;

  const AssignWorkOrder(this.assignWorkOrderData);

  @override
  List<Object> get props => [assignWorkOrderData];
}

class FetchParticipant extends WorkOrderEvent {
  final int idWorkorder;
  const FetchParticipant(this.idWorkorder);
}

class UpdateWorkOrder extends WorkOrderEvent {
  final WorkorderModel workorder;

  const UpdateWorkOrder(this.workorder);
}
