import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/department_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class DepartmentService {
  // Fetch Department data from API
  Future<List<DepartmentModel>> fetchDepartment() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      // Request ke API untuk mendapatkan daftar kantor
      final res = await http.get(
        Uri.parse('$baseUrl/departments'),
        headers: {
          'Authorization': token, // Kirim token di header untuk otentikasi
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan return daftar department
        final data = jsonDecode(res.body)['data'];
        return List<DepartmentModel>.from(
                data.map((department) => DepartmentModel.fromJson(department)))
            .toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }

  Future<DepartmentModel> fetchDepartmentById(int departmentId) async {
    try {
      final token = await AuthService().getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/departments/$departmentId'),
        headers: {
          'Authorization': token,
        },
      );

      // print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Pastikan 'success' bernilai true dan 'data' ada
        if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
          final data = jsonResponse['data'];
          return DepartmentModel.fromJson(
              data); // Mengonversi data menjadi DepartmentModel
        } else {
          // Jika status success tidak true atau data tidak ada
          throw Exception(
              'Failed to load department data: ${jsonResponse['message']}');
        }
      } else {
        throw Exception(
            'Error fetching department data: ${response.statusCode}');
      }
    } catch (e) {
      // Menangani kesalahan dan melempar kembali exception
      rethrow;
    }
  }
}
