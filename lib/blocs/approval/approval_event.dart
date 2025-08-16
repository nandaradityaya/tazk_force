part of 'approval_bloc.dart';

sealed class ApprovalEvent extends Equatable {
  const ApprovalEvent();

  @override
  List<Object> get props => [];
}

class FetchApprovals extends ApprovalEvent {}
