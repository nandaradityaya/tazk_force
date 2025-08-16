import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:tazk_force/models/overtime_model.dart';

abstract class OvertimeEvent extends Equatable {
  const OvertimeEvent();

  @override
  List<Object> get props => [];
}

// Event untuk fetch data overtimes
class FetchOvertimes extends OvertimeEvent {}

class AddOvertime extends OvertimeEvent {
  final OvertimeModel overtime;
  final PlatformFile? attachment;

  const AddOvertime(this.overtime, this.attachment);

  @override
  List<Object> get props => [overtime, attachment!];
}

class ApproveOvertime extends OvertimeEvent {
  final String idOvertime;

  const ApproveOvertime(this.idOvertime);

  @override
  List<Object> get props => [idOvertime];
}

class RejectOvertime extends OvertimeEvent {
  final String idOvertime;

  const RejectOvertime(this.idOvertime);

  @override
  List<Object> get props => [idOvertime];
}
