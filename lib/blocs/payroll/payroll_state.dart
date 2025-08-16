part of 'payroll_bloc.dart';

sealed class PayrollState extends Equatable {
  const PayrollState();

  @override
  List<Object> get props => [];
}

final class PayrollInitial extends PayrollState {}

class PayrollLoading extends PayrollState {}

class PayrollSuccess extends PayrollState {
  final List<PayrollModel> payrolls;

  const PayrollSuccess(this.payrolls);

  @override
  List<Object> get props => [payrolls];
}

class PayrollFailure extends PayrollState {
  final String error;

  const PayrollFailure(this.error);

  @override
  List<Object> get props => [error];
}
