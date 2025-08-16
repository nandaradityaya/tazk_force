import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:tazk_force/models/leave_model.dart';

sealed class LeaveEvent extends Equatable {
  const LeaveEvent();

  @override
  List<Object> get props => [];
}

class FetchLeaves extends LeaveEvent {} // Event untuk mengambil data izin

class SubmitLeave extends LeaveEvent {
  final LeaveModel leave;
  final PlatformFile? file;

  const SubmitLeave(this.leave, this.file);

  @override
  List<Object> get props => [leave, file!];
}

class ApproveLeave extends LeaveEvent {
  final String idLeave;

  const ApproveLeave(this.idLeave);

  @override
  List<Object> get props => [idLeave];
}

class RejectLeave extends LeaveEvent {
  final String idLeave;

  const RejectLeave(this.idLeave);

  @override
  List<Object> get props => [idLeave];
}
