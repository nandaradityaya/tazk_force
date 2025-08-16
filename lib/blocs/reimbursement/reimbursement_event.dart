part of 'reimbursement_bloc.dart';

sealed class ReimbursementEvent extends Equatable {
  const ReimbursementEvent();

  @override
  List<Object> get props => [];
}

class ReimbursementGet extends ReimbursementEvent {}

class ReimbursementCreate extends ReimbursementEvent {
  final String dateReimburse;
  final int reimburseTypeId;
  final double amount;
  final String description;
  final PlatformFile? attachment;
  final PlatformFile? attachment2;
  final PlatformFile? attachment3;

  const ReimbursementCreate({
    required this.dateReimburse,
    required this.reimburseTypeId,
    required this.amount,
    required this.description,
    this.attachment,
    this.attachment2,
    this.attachment3,
  });

  @override
  List<Object> get props => [
        dateReimburse,
        reimburseTypeId,
        amount,
        description,
        attachment!,
        attachment2!,
        attachment3!,
      ];
}
