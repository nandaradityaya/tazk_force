import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/payroll_model.dart';
import 'package:tazk_force/services/payroll_service.dart';
part 'payroll_event.dart';
part 'payroll_state.dart';

class PayrollBloc extends Bloc<PayrollEvent, PayrollState> {
  final PayrollService payrollService;
  PayrollBloc(this.payrollService) : super(PayrollInitial()) {
    on<FetchPayrolls>((event, emit) async {
      emit(PayrollLoading());
      try {
        final payrolls = await payrollService.fetchPayrollByEmployeeId();
        emit(PayrollSuccess(payrolls));
      } catch (e) {
        emit(PayrollFailure(e.toString()));
      }
    });
  }
}
