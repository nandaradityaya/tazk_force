part of 'payroll_bloc.dart';
sealed class PayrollEvent extends Equatable {
  const PayrollEvent();
  @override
  List<Object> get props => [];
}
class FetchPayrolls extends PayrollEvent {}