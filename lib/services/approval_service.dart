import 'package:tazk_force/models/approval_level_model.dart';
import 'package:tazk_force/models/approval_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/shared_values.dart';

class ApprovalService {
  Future<List<ApprovalModel>> fetchApprovals() async {
    final token = await AuthService().getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/approvals'),
      headers: {
        'Authorization': token,
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List<dynamic> data = jsonData['data'];
      return data.map((item) => ApprovalModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load approvals data');
    }
  }

  // Future<List<ApprovalModel>> fetchApprovalLevel(String type, int id) async {
  //   final token = await AuthService().getToken();
  //   final response = await http.get(
  //     Uri.parse('$baseUrl/approvals/approval/$type/$id'), // id tetap int
  //     headers: {
  //       'Authorization': token,
  //     },
  //   );

  //   if (response.statusCode == 200) {
  //     final jsonData = json.decode(response.body);
  //     print("API Response: $jsonData");
  //     List<dynamic> data = jsonData['data']['data']; // Mengakses data level
  //     return data.map((item) => ApprovalModel.fromJson(item)).toList();
  //   } else {
  //     throw Exception('Failed to load approval details');
  //   }
  // }
  Future<List<ApprovalLevelModel>> fetchApprovalLevel(
      String type, int id) async {
    final token = await AuthService().getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/approvals/approval/$type/$id'),
      headers: {'Authorization': token},
    );

    // print("API Level");
    // print("API Level Response: ${response.body}");

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List<dynamic> data = jsonData['data']['data'];
      return data.map((item) => ApprovalLevelModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load approval details');
    }
  }
}

// class LeavesService extends ApprovalService {
//   // Mendapatkan data approval untuk leaves
//   Future<List<ApprovalModel>> getLeavesApproval(int id) {
//     return fetchApprovalLevel('leaves', id);
//   }
// }

// class ReimbursesService extends ApprovalService {
//   // Mendapatkan data approval untuk reimburses
//   Future<List<ApprovalModel>> getReimbursesApproval(int id) {
//     return fetchApprovalLevel('reimburses', id);
//   }
// }

// class OvertimesService extends ApprovalService {
//   // Mendapatkan data approval untuk overtimes
//   Future<List<ApprovalModel>> getOvertimesApproval(int id) {
//     return fetchApprovalLevel('overtimes', id);
//   }
// }
