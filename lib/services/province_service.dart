import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/province_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class ProvinceService {
  Future<List<ProvinceModel>> fetchProvince() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/provinces'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan langsung return daftar province
        final data =
            jsonDecode(res.body); // Langsung ambil respons tanpa 'data'
        return List<ProvinceModel>.from(
            data.map((province) => ProvinceModel.fromJson(province))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }

  Future<ProvinceModel> fetchProvinceById(int provinceId) async {
    try {
      final token = await AuthService().getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/provinces/$provinceId'),
        headers: {
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Langsung konversi jsonResponse menjadi ProvinceModel
        return ProvinceModel.fromJson(
            jsonResponse); // Mengonversi data menjadi ProvinceModel
      } else {
        throw Exception('Error fetching province data: ${response.statusCode}');
      }
    } catch (e) {
      // Menangani kesalahan dan melempar kembali exception
      rethrow;
    }
  }
}
