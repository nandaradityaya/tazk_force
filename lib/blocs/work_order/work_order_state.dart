part of 'work_order_bloc.dart';

sealed class WorkOrderState extends Equatable {
  const WorkOrderState();

  @override
  List<Object> get props => [];
}

final class WorkOrderInitial extends WorkOrderState {}

class WorkOrderLoading extends WorkOrderState {}

class WorkOrderSuccess extends WorkOrderState {
  final List<WorkorderModel> workorders;
  const WorkOrderSuccess(this.workorders);
  @override
  List<Object> get props => [workorders];
}

class WorkOrderParticipantSuccess extends WorkOrderState {
  final List<WorkorderParticipantModel> workordersParticipant;
  const WorkOrderParticipantSuccess(this.workordersParticipant);

  @override
  List<Object> get props => [workordersParticipant];
}

class WorkOrderCommentSuccess extends WorkOrderState {
  final List<WorkOrderComment> workorderComments;
  const WorkOrderCommentSuccess(this.workorderComments);
  @override
  List<Object> get props => [workorderComments];
}

class WorkOrderFailure extends WorkOrderState {
  final String error;
  const WorkOrderFailure(this.error);
  @override
  List<Object> get props => [error];
}

class WorkOrderProgressUpdated extends WorkOrderState {}

class WorkOrderAssignSuccess extends WorkOrderState {
  final List<WorkorderModel> assignWorkorders;
  const WorkOrderAssignSuccess(this.assignWorkorders);
  @override
  List<Object> get props => [assignWorkorders];
}

class WorkOrderUpdatedSuccess extends WorkOrderState {
  final WorkorderModel workorder;

  const WorkOrderUpdatedSuccess(this.workorder);
  @override
  List<Object> get props => [workorder];
}

class WorkOrderUpdateFailure extends WorkOrderState {
  final String error;

  const WorkOrderUpdateFailure(this.error);

  @override
  List<Object> get props => [error];
}
