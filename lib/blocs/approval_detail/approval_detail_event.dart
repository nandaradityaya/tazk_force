part of 'approval_detail_bloc.dart';

sealed class ApprovalDetailEvent extends Equatable {
  const ApprovalDetailEvent();

  @override
  List<Object> get props => [];
}

class FetchApprovalDetail extends ApprovalDetailEvent {
  final int idApproval;

  FetchApprovalDetail(this.idApproval);
}

class ApproveApproval extends ApprovalDetailEvent {
  final int idApproval;
  final String note;

  ApproveApproval(this.idApproval, this.note);
}

class RejectApproval extends ApprovalDetailEvent {
  final int idApproval;
  final String note;

  RejectApproval(this.idApproval, this.note);
}
