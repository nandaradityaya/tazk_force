import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/office_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class OfficeService {
  // Fetch office data from API
  Future<List<OfficeModel>> fetchOffice() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      // Request ke API untuk mendapatkan daftar kantor
      final res = await http.get(
        Uri.parse('$baseUrl/offices'),
        headers: {
          'Authorization': token, // Kirim token di header untuk otentikasi
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan return daftar office
        final data = jsonDecode(res.body)['data'];
        return List<OfficeModel>.from(
            data.map((office) => OfficeModel.fromJson(office))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }

  Future<OfficeModel> fetchOfficeById(int officeId) async {
    try {
      final token = await AuthService().getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/offices/$officeId'),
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
          return OfficeModel.fromJson(
              data); // Mengonversi data menjadi OfficeModel
        } else {
          // Jika status success tidak true atau data tidak ada
          throw Exception(
              'Failed to load office data: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Error fetching office data: ${response.statusCode}');
      }
    } catch (e) {
      // Menangani kesalahan dan melempar kembali exception
      rethrow;
    }
  }
}
