import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/payroll_detail_model.dart';
import 'package:tazk_force/services/payroll_detail_service.dart';

part 'payroll_detail_event.dart';
part 'payroll_detail_state.dart';

class PayrollDetailBloc extends Bloc<PayrollDetailEvent, PayrollDetailState> {
  final PayrollDetailService payrollDetailService;

  PayrollDetailBloc(this.payrollDetailService) : super(PayrollDetailInitial()) {
    on<FetchPayrollDetail>((event, emit) async {
      emit(PayrollDetailLoading());
      try {
        final payrollDetail =
            await payrollDetailService.fetchPayrollDetailById(event.idPayroll);
        emit(PayrollDetailSuccess(payrollDetail!));
      } catch (e) {
        emit(PayrollDetailFailure(e.toString()));
      }
    });
  }
}
