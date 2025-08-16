import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/district_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class DistrictService {
  Future<List<DistrictModel>> fetchDistrict() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/districts'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan langsung return daftar district
        final data =
            jsonDecode(res.body); // Langsung ambil respons tanpa 'data'
        return List<DistrictModel>.from(
            data.map((district) => DistrictModel.fromJson(district))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }

  Future<DistrictModel> fetchDistrictById(int districtId) async {
    try {
      final token = await AuthService().getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/districts/$districtId'),
        headers: {
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Langsung konversi jsonResponse menjadi DistrictModel
        return DistrictModel.fromJson(
            jsonResponse); // Mengonversi data menjadi DistrictModel
      } else {
        throw Exception('Error fetching district data: ${response.statusCode}');
      }
    } catch (e) {
      // Menangani kesalahan dan melempar kembali exception
      rethrow;
    }
  }

  Future<List<DistrictModel>> fetchDistrictsByCity(int cityId) async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/districts/city/$cityId'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan langsung return daftar district
        final data =
            jsonDecode(res.body); // Langsung ambil respons tanpa 'data'
        return List<DistrictModel>.from(
            data.map((district) => DistrictModel.fromJson(district))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }
}
