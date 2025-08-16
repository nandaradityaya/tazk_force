part of 'absence_bloc.dart';

sealed class AbsenceEvent extends Equatable {
  const AbsenceEvent();

  @override
  List<Object> get props => [];
}

class FetchAbsences extends AbsenceEvent {}

class FetchCheckPoints extends AbsenceEvent {
  final String date;

  const FetchCheckPoints(this.date);

  @override
  List<Object> get props => [date];
}

class FetchAbsenceDetail extends AbsenceEvent {
  const FetchAbsenceDetail();
}
