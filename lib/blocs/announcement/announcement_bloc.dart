import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/announcement_model.dart';
import 'package:tazk_force/services/anouncement_service.dart';

part 'announcement_event.dart';
part 'announcement_state.dart';

class AnnouncementBloc extends Bloc<AnnouncementEvent, AnnouncementState> {
  AnnouncementBloc() : super(AnnouncementInitial()) {
    on<AnnouncementEvent>((event, emit) async {
      emit(AnnouncementLoading());
      try {
        final announcements = await AnnouncementService().fetchAnnouncement();
        emit(AnnouncementSuccess(announcements));
      } catch (e) {
        // print("Failed to fetch teams: $e");
        emit(AnnouncementFailed(e.toString()));
      }
    });
  }
}
