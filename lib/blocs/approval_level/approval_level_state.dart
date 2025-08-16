part of 'approval_level_bloc.dart';

sealed class ApprovalLevelState extends Equatable {
  const ApprovalLevelState();

  @override
  List<Object> get props => [];
}

final class ApprovalLevelInitial extends ApprovalLevelState {}

class ApprovalLoading extends ApprovalLevelState {}

class ApprovalSuccess extends ApprovalLevelState {
  final List<ApprovalLevelModel> approvals;

  const ApprovalSuccess(this.approvals);

  @override
  List<Object> get props => [approvals];
}

class ApprovalFailure extends ApprovalLevelState {
  final String error;

  const ApprovalFailure(this.error);

  @override
  List<Object> get props => [error];
}
