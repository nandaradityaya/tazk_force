import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/leave_model.dart';

sealed class LeaveState extends Equatable {
  const LeaveState();

  @override
  List<Object> get props => [];
}

class LeaveInitial extends LeaveState {}

class LeaveLoading extends LeaveState {}

class LeaveSuccess extends LeaveState {
  final List<LeaveModel> leaves;

  const LeaveSuccess(this.leaves);

  @override
  List<Object> get props => [leaves];
}

class LeaveFailed extends LeaveState {
  final String error;

  const LeaveFailed(this.error);

  @override
  List<Object> get props => [error];
}

class LeaveApplied extends LeaveState {}

class LeaveApproved extends LeaveState {
  final String message;

  const LeaveApproved(this.message);

  @override
  List<Object> get props => [message];
}

class LeaveRejected extends LeaveState {
  final String message;

  const LeaveRejected(this.message);

  @override
  List<Object> get props => [message];
}
