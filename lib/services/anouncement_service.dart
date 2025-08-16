import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/announcement_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class AnnouncementService {
  Future<List<AnnouncementModel>> fetchAnnouncement() async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/pengumuman'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      // print("Pesan: $res");

      if (res.statusCode == 200) {
        return List<AnnouncementModel>.from(jsonDecode(res.body)['data'].map(
                (announcement) => AnnouncementModel.fromJson(announcement)))
            .toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }
}
