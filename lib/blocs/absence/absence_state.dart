part of 'absence_bloc.dart';

sealed class AbsenceState extends Equatable {
  const AbsenceState();

  @override
  List<Object> get props => [];
}

final class AbsenceInitial extends AbsenceState {}

class AbsenceLoading extends AbsenceState {}

class AbsenceSuccess extends AbsenceState {
  final List<AbsenceModel> absences;

  const AbsenceSuccess(this.absences);

  @override
  List<Object> get props => [absences];
}

class AbsenceFailure extends AbsenceState {
  final String error;

  const AbsenceFailure(this.error);

  @override
  List<Object> get props => [error];
}

class AbsenceCheckPointsSuccess extends AbsenceState {
  final List<CheckPointModel> checkPoints;

  const AbsenceCheckPointsSuccess(this.checkPoints);

  @override
  List<Object> get props => [checkPoints];
}

class AbsenceCheckPointsFailure extends AbsenceState {
  final String error;

  const AbsenceCheckPointsFailure(this.error);

  @override
  List<Object> get props => [error];
}

class AbsenceDetailSuccess extends AbsenceState {
  final List<AbsenceData> detailAbsences;

  const AbsenceDetailSuccess(this.detailAbsences);
}

class AbsenceDetailFailure extends AbsenceState {
  final String error;

  const AbsenceDetailFailure(this.error);
}
