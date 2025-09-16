import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/employee_contact_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/employee_office.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class EmployeeService {
  // Fetch employee data related to the logged-in user
  Future<List<EmployeeModel>> getEmployee() async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/employees/all'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      // if (res.statusCode == 200) {
      //   final List<dynamic> data = jsonDecode(res.body)['data'];
      //   if (data.isNotEmpty) {
      //     return EmployeeModel.fromJson(
      //         data[0]); // Assuming first employee entry is used
      //   } else {
      //     throw 'Employee data not found';
      //   }
      // } else {
      //   throw jsonDecode(res.body)['message'];
      // }
      // print(res.body);
      if (res.statusCode == 200) {
        return List<EmployeeModel>.from(jsonDecode(res.body)['data']
            .map((employee) => EmployeeModel.fromJson(employee))).toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<EmployeeModel>> getEmployeeByUserId() async {
    try {
      final token = await AuthService().getToken();
      const storage = FlutterSecureStorage();
      String? userId =
          await storage.read(key: 'userId'); // Ambil userId dari local storage

      if (userId == null) throw 'User ID tidak ditemukan';

      final res = await http.get(
        Uri.parse(
            '$baseUrl/employees?userId=$userId'), // Filter langsung di query API jika memungkinkan
        headers: {
          'Authorization': token,
        },
      );

// Print response untuk memeriksa data yang diterima
      // print('Status code: ${res.statusCode}');
      // print('Response body: ${res.body}');
      if (res.statusCode == 200) {
        List<EmployeeModel> employees = List<EmployeeModel>.from(
          jsonDecode(res.body)['data']
              .map((employee) => EmployeeModel.fromJson(employee)),
        );

        // Hanya kembalikan employee dengan userId yang sesuai
        return employees
            .where((emp) => emp.userId.toString() == userId)
            .toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  // Fetch employee data related to the logged-in user
  Future<EmployeeModel?> getEmployeeForLoggedInUser() async {
    try {
      final token = await AuthService().getToken();
      const storage = FlutterSecureStorage();
      final userIdStr =
          await storage.read(key: 'userId'); // Ambil userId dari storage

      if (userIdStr == null) throw 'User ID tidak ditemukan';
      final userId = int.tryParse(userIdStr);

      // Buat URL endpoint dengan userId dinamis
      final url = Uri.parse('$baseUrl/employees/user-id/$userId');
      final res = await http.get(
        url,
        headers: {
          'Authorization': token,
        },
      );
      print('➡️ GET $url dipanggil');
      // print('Status code: ${res.statusCode}');
      // print('Response body: ${res.body}');

      // Print response untuk debugging
      // print('Status code: ${res.statusCode}');
      // print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        // Decode JSON data menjadi Map
        final data = jsonDecode(res.body)['data'] as Map<String, dynamic>;

        // Mengonversi data Map menjadi instance EmployeeModel
        return EmployeeModel.fromJson(data);
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  Future<EmployeeProfileModel?> getEmployeeId() async {
    try {
      final token = await AuthService().getToken();
      const storage = FlutterSecureStorage();
      final idEmployeeStr = await storage.read(
          key: 'idEmployee'); // Ambil idEmployee dari storage

      if (idEmployeeStr == null) throw 'User ID tidak ditemukan';
      final idEmployee = int.tryParse(idEmployeeStr);

      // Buat URL endpoint dengan idEmployee dinamis
      final res = await http.get(
        Uri.parse(
            '$baseUrl/employees/$idEmployee'), // URL endpoint yang diperbarui
        headers: {
          'Authorization': token,
        },
      );

      // Print response untuk debugging
      // print('Status code: ${res.statusCode}');
      // print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        // Decode JSON data menjadi Map
        final data = jsonDecode(res.body)['data'] as Map<String, dynamic>;

        // Mengonversi data Map menjadi instance EmployeeModel
        return EmployeeProfileModel.fromJson(data);
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  Future<EmployeeModel?> getEmployeeById(int employeeId) async {
    try {
      final token =
          await AuthService().getToken(); // Ambil token jika diperlukan

      final res = await http.get(
        Uri.parse(
            '$baseUrl/employees?page=1&limit=10'), // Gunakan endpoint yang ada
        headers: {
          'Authorization': token, // Jika API memerlukan autentikasi
        },
      );

      // Print response untuk memeriksa data yang diterima
      // print('Status code: ${res.statusCode}');
      // print('Response body: ${res.body}');

      if (res.statusCode == 200) {
        List<dynamic> data = jsonDecode(res.body)['data'];

        // Filter karyawan berdasarkan employeeId
        Map<String, dynamic>? employeeData = data.firstWhere(
          (employee) => employee['idEmployee'] == employeeId,
          orElse: () => null,
        );

        if (employeeData != null) {
          return EmployeeModel.fromJson(employeeData);
        } else {
          print('Employee not found');
          return null; // Jika employee tidak ditemukan
        }
      } else {
        throw jsonDecode(res.body)['message'];
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }

  Future<List<EmployeeModel>> fetchEmployeesByOfficeId(int officeId) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/employees/office-id/$officeId'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      if (res.statusCode == 200) {
        return List<EmployeeModel>.from(jsonDecode(res.body)['data']
            .map((employee) => EmployeeModel.fromJson(employee))).toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfilePhoto(int idEmployee, File profilePhoto) async {
    try {
      final token = await AuthService().getToken();
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/users/update-photo/$idEmployee'),
      );

      // Menambahkan header Authorization
      request.headers['Authorization'] = token;

      // Cek MIME type file
      final mimeType = lookupMimeType(profilePhoto.path); // Deteksi MIME type
      if (mimeType != null) {
        final mediaType = MediaType.parse(mimeType);

        // Tambahkan file sebagai MultipartFile
        request.files.add(
          await http.MultipartFile.fromPath(
            'profilePhoto', // Nama field yang diharapkan API
            profilePhoto.path,
            contentType: mediaType,
          ),
        );
      } else {
        throw Exception('File does not have a valid MIME type');
      }

      final response = await request.send();
      // final responseString = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        // print('Profile photo updated successfully');
      } else {
        // print(
        //     'Failed to update profile photo. Status code: ${response.statusCode}');
        // print('Response body: $responseString');
        throw Exception('Failed to update profile photo');
      }
    } catch (e) {
      // print('Error while updating profile photo: $e');
      rethrow;
    }
  }

  Future<void> updateEmployeeProfile(EmployeeProfileModel employee) async {
    try {
      final token = await AuthService().getToken();
      // print("Updating profile with data: ${employee.toJson()}"); // Debugging
      final response = await http.put(
        Uri.parse('$baseUrl/employees/${employee.idEmployee}'),
        headers: {
          'Authorization': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(employee.toJson()), // Pastikan idEmployee ada di sini
      );

      if (response.statusCode == 200) {
        // print("Profile updated successfully!");
      } else {
        // print("Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      // print("Error during update: $e");
      rethrow;
    }
  }

  Future<List<EmployeeContact>> getContacts() async {
    try {
      final token = await AuthService().getToken(); // Ambil token login
      final res = await http.get(
        Uri.parse('$baseUrl/employees/contact'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['data'];
        return List<EmployeeContact>.from(
          data.map((item) => EmployeeContact.fromJson(item)),
        );
      }

      throw jsonDecode(res.body)['message'] ?? 'Gagal memuat kontak';
    } catch (e) {
      rethrow;
    }
  }

  Future<List<EmployeeOffice>> getOfficesByUserId() async {
    try {
      final token = await AuthService().getToken();
      const storage = FlutterSecureStorage();
      final userId = await storage.read(key: 'userId');

      if (userId == null) throw 'User ID tidak ditemukan';

      final res = await http.get(
        Uri.parse('$baseUrl/employees/office/$userId'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['data'];
        return EmployeeOffice.fromJsonList(data);
      }

      throw jsonDecode(res.body)['message'] ?? 'Gagal memuat lokasi kantor';
    } catch (e) {
      rethrow;
    }
  }
}
