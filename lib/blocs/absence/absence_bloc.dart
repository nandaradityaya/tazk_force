import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/check_point_model.dart';
import 'package:tazk_force/services/absence_service.dart';

part 'absence_event.dart';
part 'absence_state.dart';

class AbsenceBloc extends Bloc<AbsenceEvent, AbsenceState> {
  final AbsenceService absenceService;

  AbsenceBloc(this.absenceService) : super(AbsenceInitial()) {
    on<AbsenceEvent>((event, emit) async {
      if (event is FetchAbsences) {
        try {
          emit(AbsenceLoading());
          final absences = await absenceService.getAbsences();
          emit(AbsenceSuccess(absences));
        } catch (e) {
          emit(AbsenceFailure(e.toString()));
        }
      } else if (event is FetchCheckPoints) {
        try {
          emit(AbsenceLoading());
          final checkPoints = await absenceService.getCheckPoints(event.date);
          emit(AbsenceCheckPointsSuccess(checkPoints));
        } catch (e) {
          emit(AbsenceCheckPointsFailure(e.toString()));
        }
      } else if (event is FetchAbsenceDetail) {
        try {
          emit(AbsenceLoading());
          final detail = await absenceService.getDetailAbsence();
          emit(AbsenceDetailSuccess(detail));
        } catch (e) {
          emit(AbsenceDetailFailure(e.toString()));
        }
      }
    });
  }
}
