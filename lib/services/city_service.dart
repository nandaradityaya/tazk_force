import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/city_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class CityService {
  Future<List<CityModel>> fetchCity() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/cities'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan langsung return daftar city
        final data =
            jsonDecode(res.body); // Langsung ambil respons tanpa 'data'
        return List<CityModel>.from(
            data.map((city) => CityModel.fromJson(city))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }

  Future<CityModel> fetchCityById(int cityId) async {
    try {
      final token = await AuthService().getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/cities/$cityId'),
        headers: {
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Langsung konversi jsonResponse menjadi CityModel
        return CityModel.fromJson(
            jsonResponse); // Mengonversi data menjadi CityModel
      } else {
        throw Exception('Error fetching city data: ${response.statusCode}');
      }
    } catch (e) {
      // Menangani kesalahan dan melempar kembali exception
      rethrow;
    }
  }

  Future<List<CityModel>> fetchCitiesByProvince(int provinceId) async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/cities/province/$provinceId'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan langsung return daftar city
        final data =
            jsonDecode(res.body); // Langsung ambil respons tanpa 'data'
        return List<CityModel>.from(
            data.map((city) => CityModel.fromJson(city))).toList();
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
