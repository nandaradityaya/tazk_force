import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tazk_force/models/payroll_detail_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_values.dart';

class PayrollDetailService {
  Future<PayrollDetailModel?> fetchPayrollDetailById(int idPayroll) async {
    final token = await AuthService().getToken();

    // Mengambil data employee
    final employee = await fetchEmployeeData();
    if (employee == null) {
      throw Exception('Employee data not found');
    }

    final idEmployee = employee.idEmployee;

    // Request ke endpoint
    final response = await http.get(
      Uri.parse(
          '$baseUrl/payrollDetails/employee/$idEmployee/payroll/$idPayroll'),
      headers: {
        'Authorization': token,
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final data = jsonData['data'] as List<dynamic>;
      if (data.isNotEmpty) {
        return PayrollDetailModel.fromJson(data.first);
      } else {
        throw Exception('Payroll detail not found');
      }
    } else {
      throw Exception('Failed to load payroll detail');
    }
  }
}
