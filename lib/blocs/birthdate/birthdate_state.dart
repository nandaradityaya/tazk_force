part of 'birthdate_bloc.dart';

sealed class BirthdateState extends Equatable {
  const BirthdateState();

  @override
  List<Object> get props => [];
}

final class BirthdateInitial extends BirthdateState {}

final class BirthdateLoading extends BirthdateState {}

final class BirthdateFailed extends BirthdateState {
  final String e;
  const BirthdateFailed(this.e);

  @override
  List<Object> get props => [e];
}

class BirthdateSuccess extends BirthdateState {
  final List<BirthdateModel> birthdates;
  const BirthdateSuccess(this.birthdates);
  @override
  List<Object> get props => [birthdates];

  BirthdateModel? get team => null;
}
