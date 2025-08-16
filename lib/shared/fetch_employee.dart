import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/employee_office.dart';
import 'package:tazk_force/services/employee_service.dart';

Future<EmployeeModel?> fetchEmployeeData() async {
  try {
    final employeeService = EmployeeService();
    // Mengambil employee yang terkait dengan user yang sedang login
    return await employeeService.getEmployeeForLoggedInUser();
  } catch (e) {
    print('Error fetching employee data: $e');
    return null;
  }
}

Future<List<EmployeeOffice>> fetchEmployeeOffice() async {
  try {
    final employeeService = EmployeeService();
    return await employeeService.getOfficesByUserId();
  } catch (e) {
    print('Error fetching employee office data: $e');
    return []; // atau bisa juga null jika lebih cocok dengan pemakaian Anda
  }
}

Future<EmployeeProfileModel?> fetchEmployeeDataByEmployeeId() async {
  try {
    final employeeService = EmployeeService();
    // Mengambil employee yang terkait dengan user yang sedang login
    return await employeeService.getEmployeeId();
  } catch (e) {
    // print('Error fetching employee data: $e');
    return null;
  }
}

Future<EmployeeModel?> fetchRelaionEmployeeData(String employeeId) async {
  try {
    final employeeService = EmployeeService();
    final employees = await employeeService.getEmployee();

    // Find employee by employeeId or return null if not found
    return employees
            .where((employee) => employee.idEmployee.toString() == employeeId)
            .isEmpty
        ? null
        : employees.firstWhere(
            (employee) => employee.idEmployee.toString() == employeeId);
  } catch (e) {
    print('Error fetching employee data: $e');
    return null;
  }
}
