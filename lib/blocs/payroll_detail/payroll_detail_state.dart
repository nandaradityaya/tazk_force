part of 'payroll_detail_bloc.dart';

sealed class PayrollDetailState extends Equatable {
  const PayrollDetailState();

  @override
  List<Object?> get props => [];
}

final class PayrollDetailInitial extends PayrollDetailState {}

class PayrollDetailLoading extends PayrollDetailState {}

class PayrollDetailSuccess extends PayrollDetailState {
  final PayrollDetailModel payrollDetail;

  const PayrollDetailSuccess(this.payrollDetail);

  @override
  List<Object?> get props => [payrollDetail];
}

class PayrollDetailFailure extends PayrollDetailState {
  final String error;

  const PayrollDetailFailure(this.error);

  @override
  List<Object?> get props => [error];
}
