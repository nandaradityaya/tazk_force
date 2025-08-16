import 'dart:convert';
// import 'package:tazk_force/models/signup_up_form.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:tazk_force/models/sign_in_form_model.dart';
// import 'package:tazk_force/models/sign_up_form_model.dart';
import 'package:tazk_force/models/user_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// import '../models/signin_form_model.dart';

class AuthService {
  Future<UserModel> login(SignInFormModel data, String androidId) async {
    try {
      // Ambil FCM Token
      final fcmToken = await FirebaseMessaging.instance.getToken() ?? '';

      // Sertakan firebase_id dalam data login
      final updatedData = SignInFormModel(
        username: data.username,
        password: data.password,
        firebaseId: fcmToken, // Tambahkan firebase_id ke dalam data login
        deviceId: androidId, // device id or android id
        // deviceId: "d6218359e0493234", // for development nanda
      );

      // // Print data yang akan dikirim ke server (username, password, firebase_id)
      // print('Username: ${updatedData.username}');
      // print('Password: ${updatedData.password}');
      // print('FCM Token login: ${updatedData.firebaseId}'); // Print FCM Token
      // print('updated data: ${updatedData.deviceId}');
      // print(
      //     'Android Id: ${androidId.isNotEmpty ? androidId : 'Android ID is null or empty'}');

      final res = await http.post(
        Uri.parse('$baseUrl/auth/login-mobile'),
        body: updatedData.toJson(),
      );

      // Print response body untuk debugging
      // print('Response status: ${res.statusCode}');
      // print('Response body: ${res.body}'); // Print body response

      if (res.statusCode == 200) {
        UserModel user = UserModel.fromJson(jsonDecode(res.body));
        // print('isReset: ${user.employeeData?.isReset}');
        user = user.copyWith(
            username: data.username,
            password: data.password,
            employeeData: user.employeeData
                ?.copyWith(isReset: user.employeeData?.isReset));

        // Decode token untuk mendapatkan idUser dari payload menggunakan jwt_decoder
        final token = user.token;
        if (token != null) {
          Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
          user = user.copyWith(
              idUser: decodedToken['idUser'],
              idEmployee: decodedToken['idEmployee']);
        }

        // print('Debug: idUser after login: ${user.idUser}');

        // Simpan credential ke local storage
        await storeCredentialToLocal(user);

        return user;
      } else if (res.statusCode == 401) {
        // Periksa error message dari response body
        final errorResponse = jsonDecode(res.body);
        if (errorResponse['error'] == 'Invalid Device') {
          throw "Invalid Device";
        } else if (errorResponse['error'] == 'Invalid username or password') {
          throw "Invalid username & password";
        } else {
          throw errorResponse['message'] ?? "Unauthorized access";
        }
      } else {
        throw jsonDecode(res.body)['message'];
      }
    } catch (e) {
      rethrow;
    }
  }

  // Future<void> logOut() async {
  //   try {
  //     // ambil tokennya
  //     final token = await getToken();

  //     final res = await http.post(
  //       Uri.parse('$baseUrl/auth/logout'),
  //       headers: {
  //         'Authorization': token, // Auth ambil tokennya
  //       },
  //     );

  //     if (res.statusCode == 200) {
  //       await clearLocalStorage();
  //     } else {
  //       throw jsonDecode(res.body)['message'];
  //     }
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  Future<void> logOut() async {
    try {
      // Menghapus kredensial dari local storage
      await clearLocalStorage();

      // Jika perlu, Anda bisa menambahkan logika tambahan di sini, misalnya mengarahkan pengguna ke halaman login kembali.
      // Contoh:
      // Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      rethrow;
    }
  }

// untuk menyimpan session login
  Future<void> storeCredentialToLocal(UserModel user) async {
    try {
      const storage = FlutterSecureStorage();
      // print('cek :${user.token}');
      // print('cek :${user.username}');
      // print('cek :${user.password}');

      // write ke local storage
      if (user.idUser != null) {
        // print('Storing userId: ${user.idUser}'); // Add this log
        await storage.write(key: 'userId', value: user.idUser.toString());
      }
      if (user.idEmployee != null) {
        await storage.write(
            key: 'idEmployee', value: user.idEmployee.toString());
      }
      await storage.write(key: 'token', value: user.token);
      await storage.write(key: 'username', value: user.username);
      await storage.write(key: 'password', value: user.password);
    } catch (e) {
      rethrow;
    }
  }

  // ambil credential dari local
  Future<SignInFormModel> getCredentialFromLocal() async {
    try {
      const storage = FlutterSecureStorage();
      Map<String, String> value =
          await storage.readAll(); // baca semua yg ada di storage

      if (value['username'] == null || value['password'] == null) {
        throw 'authenticated'; // tidak terauthenticated
      } else {
        final SignInFormModel data = SignInFormModel(
          username: value['username'], // dapet dari value username
          password: value['password'], // dapet dari value password
        );
        return data;
      }
    } catch (e) {
      rethrow;
    }
  }

  // untuk mengambil token untuk di gunakan di beberapa halaman yg membutuhkan
  Future<String> getToken() async {
    String token = '';
    const storage = FlutterSecureStorage();
    String? value = await storage.read(key: 'token'); // read token doang

    // klo valuenya tidak sama dengan null maka tokennya munculin bearer
    if (value != null) {
      token = 'Bearer $value';
    }

    return token;
  }

  // clear local storage akan digunakan sewaktu logout
  Future<void> clearLocalStorage() async {
    const storage = FlutterSecureStorage();
    await storage.deleteAll();
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      final token = await getToken();

      final response = await http.put(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: {
          'Authorization': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 400) {
        // print("Server response: Current password is incorrect");
        throw "Current password is incorrect";
      } else if (response.statusCode != 200) {
        final errorMessage = jsonDecode(response.body)['message'];
        // print("Server response error: $errorMessage");
        throw errorMessage;
      }
    } catch (e) {
      // print('Error in changePassword: $e');
      rethrow; // Pastikan error dilempar kembali ke Bloc
    }
  }
}
