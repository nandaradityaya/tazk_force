part of 'approval_level_bloc.dart';

sealed class ApprovalLevelEvent extends Equatable {
  const ApprovalLevelEvent();

  @override
  List<Object> get props => [];
}

class FetchLeavesApproval extends ApprovalLevelEvent {
  final int id; // Pastikan id menggunakan tipe int

  const FetchLeavesApproval(this.id);

  @override
  List<Object> get props => [id];
}

class FetchReimbursesApproval extends ApprovalLevelEvent {
  final int id; // Pastikan id menggunakan tipe int

  const FetchReimbursesApproval(this.id);

  @override
  List<Object> get props => [id];
}

class FetchOvertimesApproval extends ApprovalLevelEvent {
  final int id; // Pastikan id menggunakan tipe int

  const FetchOvertimesApproval(this.id);

  @override
  List<Object> get props => [id];
}

class FetchApprovalLevel extends ApprovalLevelEvent {
  final String type;
  final int id;

  const FetchApprovalLevel(this.type, this.id);

  @override
  List<Object> get props => [type, id];
}
