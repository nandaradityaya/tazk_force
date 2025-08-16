import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/birthdate_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class BirthdateService {
  Future<List<BirthdateModel>> fetchBirthdatesByOfficeId(int officeId) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/employees/birthdate/$officeId'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      // print("Pesan: $res");

      if (res.statusCode == 200) {
        return List<BirthdateModel>.from(jsonDecode(res.body)['data']
            .map((birthdate) => BirthdateModel.fromJson(birthdate))).toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }
}
