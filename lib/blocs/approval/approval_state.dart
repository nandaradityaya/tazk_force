part of 'approval_bloc.dart';

sealed class ApprovalState extends Equatable {
  const ApprovalState();

  @override
  List<Object> get props => [];
}

final class ApprovalInitial extends ApprovalState {}

class ApprovalLoading extends ApprovalState {}

class ApprovalSuccess extends ApprovalState {
  final List<ApprovalModel> approvals;

  const ApprovalSuccess(this.approvals);

  @override
  List<Object> get props => [approvals];
}

class ApprovalFailure extends ApprovalState {
  final String error;

  const ApprovalFailure(this.error);

  @override
  List<Object> get props => [error];
}
