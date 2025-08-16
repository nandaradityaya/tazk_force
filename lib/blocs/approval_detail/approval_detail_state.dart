part of 'approval_detail_bloc.dart';

sealed class ApprovalDetailState extends Equatable {
  const ApprovalDetailState();

  @override
  List<Object> get props => [];
}

final class ApprovalDetailInitial extends ApprovalDetailState {}

class ApprovalDetailLoading extends ApprovalDetailState {}

class ApprovalDetailSuccess extends ApprovalDetailState {
  final ApprovalDetailModel approvalDetail;

  ApprovalDetailSuccess(this.approvalDetail);

  @override
  List<Object> get props => [approvalDetail];
}

class ApprovalDetailFailure extends ApprovalDetailState {
  final String error;

  ApprovalDetailFailure(this.error);

  @override
  List<Object> get props => [error];
}

class ApprovalDetailApproved extends ApprovalDetailState {}

class ApprovalDetailRejected extends ApprovalDetailState {}
