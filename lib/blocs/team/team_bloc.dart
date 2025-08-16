import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/team_model.dart';
import 'package:tazk_force/services/team_service.dart';

part 'team_event.dart';
part 'team_state.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc() : super(TeamInitial()) {
    on<FetchTeams>((event, emit) async {
      emit(TeamLoading());
      try {
        final teams = await TeamService().fetchTeamsByOfficeId(event.officeId);
        // print("Teams fetched successfully: ${teams.length} members");
        emit(TeamSuccess(teams));
      } catch (e) {
        // print("Failed to fetch teams: $e");
        emit(TeamFailed(e.toString()));
      }
    });
  }
}
