import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/overtime_model.dart';

abstract class OvertimeState extends Equatable {
  const OvertimeState();

  @override
  List<Object> get props => [];
}

// Initial state saat pertama kali aplikasi dijalankan
class OvertimeInitial extends OvertimeState {}

// State saat data sedang diambil (loading)
class OvertimeLoading extends OvertimeState {}

// State saat data berhasil diambil
class OvertimeSuccess extends OvertimeState {
  final List<OvertimeModel> overtimes;

  const OvertimeSuccess(this.overtimes);

  @override
  List<Object> get props => [overtimes];
}

// State jika terjadi error
class OvertimeFailure extends OvertimeState {
  final String error;

  const OvertimeFailure(this.error);

  @override
  List<Object> get props => [error];
}

class OvertimeAdded extends OvertimeState {
  final OvertimeModel overtime;

  const OvertimeAdded(this.overtime);

  @override
  List<Object> get props => [overtime];
}

class OvertimeApproved extends OvertimeState {
  final String message;

  const OvertimeApproved(this.message);

  @override
  List<Object> get props => [message];
}

class OvertimeRejected extends OvertimeState {
  final String message;

  const OvertimeRejected(this.message);

  @override
  List<Object> get props => [message];
}
