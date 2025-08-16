part of 'team_bloc.dart';

sealed class TeamState extends Equatable {
  const TeamState();

  @override
  List<Object> get props => [];
}

final class TeamInitial extends TeamState {}

final class TeamLoading extends TeamState {}

final class TeamFailed extends TeamState {
  final String e;
  const TeamFailed(this.e);

  @override
  List<Object> get props => [e];
}

class TeamSuccess extends TeamState {
  final List<TeamModel> teams;
  const TeamSuccess(this.teams);
  @override
  List<Object> get props => [teams];

  TeamModel? get team => null;
}
