import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/payroll_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_values.dart';

class PayrollService {
  Future<List<PayrollModel>> fetchPayrolls() async {
    final token = await AuthService().getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/payrolls'),
      headers: {
        'Authorization': token,
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List<dynamic> data = jsonData['data'];
      return data.map((item) => PayrollModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load payroll data');
    }
  }

  Future<List<PayrollModel>> fetchPayrollByEmployeeId() async {
    final token = await AuthService().getToken();

    // Mengambil data employee yang sedang login
    final employee = await fetchEmployeeData();
    if (employee == null) {
      throw Exception('Employee data not found');
    }

    // Menggunakan idEmployee dari employee yang diambil
    final idEmployee = employee.idEmployee;

    // Membuat URL endpoint dengan idEmployee dinamis
    final response = await http.get(
      Uri.parse('$baseUrl/payrolls/employee/$idEmployee'),
      headers: {
        'Authorization': token,
      },
    );

    // print('Status code: ${response.statusCode}');
    // print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List<dynamic> data = jsonData['data'];
      return data.map((item) => PayrollModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load payroll data');
    }
  }
}
