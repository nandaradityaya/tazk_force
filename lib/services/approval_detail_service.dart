import 'package:tazk_force/models/approval_detail_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/shared_values.dart';

class ApprovalDetailService {
  Future<ApprovalDetailModel> fetchApprovalDetail(int idApproval) async {
    final token = await AuthService().getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/approvals/$idApproval'),
      headers: {
        'Authorization': token,
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      print("API Response: $jsonData");
      return ApprovalDetailModel.fromJson(jsonData);
    } else {
      throw Exception('Failed to load approval detail');
    }
  }

  Future<bool> approveOrRejectApproval(
      int idApproval, int isApprove, String note) async {
    final token = await AuthService().getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/approvals/$idApproval'),
      headers: {
        'Authorization': token,
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'isApprove': isApprove,
        'isApproveNote': note,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to update approval');
    }
  }
}
