import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/overtime/overtime_event.dart';
import 'package:tazk_force/blocs/overtime/overtime_state.dart';
import 'package:tazk_force/services/overtime_service.dart';

class OvertimeBloc extends Bloc<OvertimeEvent, OvertimeState> {
  final OvertimeService overtimeService;

  OvertimeBloc(this.overtimeService) : super(OvertimeInitial()) {
    on<FetchOvertimes>((event, emit) async {
      try {
        emit(OvertimeLoading()); // Tampilkan loading state
        final overtimes = await overtimeService.fetchOvertimes();
        if (overtimes == null) {
          emit(const OvertimeFailure("No Overtime Request"));
        } else {
          emit(OvertimeSuccess(overtimes));
        }
      } catch (e) {
        emit(OvertimeFailure(e.toString())); // Tampilkan error state
      }
    });

    on<AddOvertime>((event, emit) async {
      try {
        emit(OvertimeLoading()); // Tampilkan loading state
        // print(
        //     'Sending overtime data to API...'); // Tambahkan log untuk melihat apakah event terpanggil

        await overtimeService.createOvertime(event.overtime, event.attachment);
        emit(OvertimeAdded(
            event.overtime)); // Tampilkan state sukses saat POST berhasil
        // print('Overtime successfully added!');
      } catch (e) {
        // print(
        //     'Error sending overtime: $e'); // Tambahkan log untuk menangani error

        emit(OvertimeFailure(e.toString())); // Tampilkan error state jika gagal
      }
    });

    on<ApproveOvertime>((event, emit) async {
      try {
        emit(OvertimeLoading());
        await overtimeService.approveOvertime(event.idOvertime);
        emit(const OvertimeApproved("Overtime approved successfully!"));
      } catch (e) {
        emit(OvertimeFailure(e.toString()));
      }
    });

    on<RejectOvertime>((event, emit) async {
      try {
        emit(OvertimeLoading());
        await overtimeService.rejectOvertime(event.idOvertime);
        emit(const OvertimeRejected("Overtime rejected successfully!"));
      } catch (e) {
        emit(OvertimeFailure(e.toString()));
      }
    });
  }
}
