part of 'birthdate_bloc.dart';

sealed class BirthdateEvent extends Equatable {
  const BirthdateEvent();

  @override
  List<Object> get props => [];
}

class BirthdateGet extends BirthdateEvent {}

class FetchBirthdates extends BirthdateEvent {
  final int officeId;
  const FetchBirthdates(this.officeId);
}
