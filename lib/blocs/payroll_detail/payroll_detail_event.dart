part of 'payroll_detail_bloc.dart';

sealed class PayrollDetailEvent extends Equatable {
  const PayrollDetailEvent();

  @override
  List<Object> get props => [];
}

class FetchPayrollDetail extends PayrollDetailEvent {
  final int idPayroll;

  const FetchPayrollDetail(this.idPayroll);

  @override
  List<Object> get props => [idPayroll];
}
