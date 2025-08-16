part of 'team_bloc.dart';

sealed class TeamEvent extends Equatable {
  const TeamEvent();

  @override
  List<Object> get props => [];
}

class TeamGet extends TeamEvent {}

class FetchTeams extends TeamEvent {
  final int officeId;
  const FetchTeams(this.officeId);
}
