import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/birthdate_model.dart';
import 'package:tazk_force/services/birthdate_service.dart';

part 'birthdate_event.dart';
part 'birthdate_state.dart';

class BirthdateBloc extends Bloc<BirthdateEvent, BirthdateState> {
  BirthdateBloc() : super(BirthdateInitial()) {
    on<FetchBirthdates>((event, emit) async {
      emit(BirthdateLoading());
      try {
        final birthdates =
            await BirthdateService().fetchBirthdatesByOfficeId(event.officeId);
        // print("Birthdate fetched successfully: ${birthdates.length} members");
        emit(BirthdateSuccess(birthdates));
      } catch (e) {
        // print("Failed to fetch teams: $e");
        emit(BirthdateFailed(e.toString()));
      }
    });
  }
}
