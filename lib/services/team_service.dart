import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/team_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class TeamService {
  Future<List<TeamModel>> fetchTeamsByOfficeId(int officeId) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/employees/office-id/$officeId'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      print("Pesan: $res");

      if (res.statusCode == 200) {
        return List<TeamModel>.from(jsonDecode(res.body)['data']
            .map((team) => TeamModel.fromJson(team))).toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }
}
