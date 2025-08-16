import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tazk_force/models/sign_in_form_model.dart';
import 'package:tazk_force/models/user_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/android_id.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<AuthEvent>((event, emit) async {
      // TODO: implement event handler

      if (event is AuthLogin) {
        try {
          emit(AuthLoading());

          String deviceId = await callNativeMethod();

          final user = await AuthService().login(event.data, deviceId);

          // Debugging nilai isReset
          // print('UserModel: ${user.employeeData?.isReset}');

          // Mengecek isReset sebelum mengarahkan ke halaman yang sesuai
          if (user.employeeData?.isReset == 1) {
            // print('Arahkan ke halaman change password');
            emit(AuthChangePasswordRequired());
          } else {
            // print('Arahkan ke halaman home');
            emit(AuthSuccess(user));
          }
        } catch (e) {
          emit(AuthFailed(e.toString()));
        }
      }

      if (event is AuthGetCurrentUser) {
        try {
          emit(AuthLoading());

          final SignInFormModel data =
              await AuthService().getCredentialFromLocal();
          // print('Event : ${data.username}');
          // print('Event : ${data.password}');
          String androidId = await callNativeMethod();
          final UserModel user =
              await AuthService().login(data, androidId); // loginkan ulang

          emit(AuthSuccess(user)); // success
        } catch (e) {
          emit(AuthFailed(e.toString()));
        }
      }

      if (event is AuthLogOut) {
        try {
          emit(AuthLoading());
          await AuthService().logOut();

          // ketika sudah logout, balikin lagi ke kondisi AuthInitial
          emit(AuthInitial());
        } catch (e) {
          emit(AuthFailed(e.toString()));
        }
      }

      if (event is AuthChangePassword) {
        try {
          emit(AuthChangePasswordLoading());
          // print("AuthChangePassword event started");

          await AuthService().changePassword(
            event.currentPassword,
            event.newPassword,
          );

          emit(AuthChangePasswordSuccess());
          // print("AuthChangePasswordSuccess emitted");
        } catch (e) {
          // print("AuthChangePasswordFailed emitted with error: $e");
          emit(AuthChangePasswordFailed(e.toString()));
        }
      }
    });
  }
}
