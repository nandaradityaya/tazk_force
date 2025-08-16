import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/dashboard_management_model.dart';
import 'package:tazk_force/models/dashboard_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/shared_values.dart';

class DashboardService {
  Future<DashboardModel> fetchDashboardData(int idEmployee) async {
    final token = await AuthService().getToken();
    final response = await http.get(
      Uri.parse(
          '$baseUrl/dashboard/dashboard_mobile/$idEmployee'), // Endpoint sesuaikan dengan API
      headers: {
        'Authorization': token,
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      if (jsonData['success'] == true) {
        return DashboardModel.fromJson(jsonData['data']);
      } else {
        throw Exception('Failed to load dashboard data');
      }
    } else {
      throw Exception('Failed to connect to API');
    }
  }

  Future<DashboardManagementModel> fetchDashboardManegementData(
      String date) async {
    final token = await AuthService().getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/hcMobile/$date'),
      headers: {'Authorization': token},
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return DashboardManagementModel.fromJson(jsonData['data'][0]);
    } else {
      throw Exception('Failed to load dashboard data');
    }
  }
}
