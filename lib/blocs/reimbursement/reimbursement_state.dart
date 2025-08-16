part of 'reimbursement_bloc.dart';

sealed class ReimbursementState extends Equatable {
  const ReimbursementState();

  @override
  List<Object> get props => [];
}

final class ReimbursementInitial extends ReimbursementState {}

final class ReimbursementLoading extends ReimbursementState {}

final class ReimbursementFailed extends ReimbursementState {
  final String e;
  const ReimbursementFailed(this.e);

  @override
  List<Object> get props => [e];
}

class ReimbursementSuccess extends ReimbursementState {
  final List<ReimbursementModel> reimbursements;
  const ReimbursementSuccess(this.reimbursements);
  @override
  List<Object> get props => [reimbursements];
}

final class ReimbursementCreated extends ReimbursementState {
  const ReimbursementCreated();
}
