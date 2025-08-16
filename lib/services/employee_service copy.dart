// import 'dart:convert';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:tazk_force/models/employee_model.dart';
// import 'package:tazk_force/shared/shared_values.dart';
// import 'auth_service.dart'; // For token

// class EmployeeService {
//   // Fetch employee data related to the logged-in user
//   Future<List<EmployeeModel>> getEmployee() async {
//     try {
//       final token = await AuthService().getToken();
//       final res = await http.get(
//         Uri.parse('$baseUrl/employees'),
//         headers: {
//           'Authorization': token, // Send token for authorization
//         },
//       );

//       // if (res.statusCode == 200) {
//       //   final List<dynamic> data = jsonDecode(res.body)['data'];
//       //   if (data.isNotEmpty) {
//       //     return EmployeeModel.fromJson(
//       //         data[0]); // Assuming first employee entry is used
//       //   } else {
//       //     throw 'Employee data not found';
//       //   }
//       // } else {
//       //   throw jsonDecode(res.body)['message'];
//       // }
//       // print(res.body);
//       if (res.statusCode == 200) {
//         return List<EmployeeModel>.from(jsonDecode(res.body)['data']
//             .map((employee) => EmployeeModel.fromJson(employee))).toList();
//       }
//       throw jsonDecode(res.body)['message'];
//     } catch (e) {
//       rethrow;
//     }
//   }

//   Future<List<EmployeeModel>> getEmployeeByUserId() async {
//     try {
//       final token = await AuthService().getToken();
//       const storage = FlutterSecureStorage();
//       String? userId =
//           await storage.read(key: 'userId'); // Ambil userId dari local storage

//       if (userId == null) throw 'User ID tidak ditemukan';

//       final res = await http.get(
//         Uri.parse(
//             '$baseUrl/employees?userId=$userId'), // Filter langsung di query API jika memungkinkan
//         headers: {
//           'Authorization': token,
//         },
//       );

// // Print response untuk memeriksa data yang diterima
//       print('Status code: ${res.statusCode}');
//       print('Response body: ${res.body}');
//       if (res.statusCode == 200) {
//         List<EmployeeModel> employees = List<EmployeeModel>.from(
//           jsonDecode(res.body)['data']
//               .map((employee) => EmployeeModel.fromJson(employee)),
//         );

//         // Hanya kembalikan employee dengan userId yang sesuai
//         return employees
//             .where((emp) => emp.userId.toString() == userId)
//             .toList();
//       }
//       throw jsonDecode(res.body)['message'];
//     } catch (e) {
//       rethrow;
//     }
//   }

//   //  Future<List<EmployeeModel>> getEmployeeByUserId() async {
//   //   try {
//   //     final token = await AuthService().getToken();
//   //     const storage = FlutterSecureStorage();
//   //     String? userId =
//   //         await storage.read(key: 'userId'); // Ambil userId dari local storage

//   //     if (userId == null) throw 'User ID tidak ditemukan';

//   //     final res = await http.get(
//   //       Uri.parse(
//   //           '$baseUrl/employees'), // Memanggil endpoint tanpa filter userId di backend
//   //       headers: {
//   //         'Authorization': token,
//   //       },
//   //     );

//   //     if (res.statusCode == 200) {
//   //       List<EmployeeModel> employees = List<EmployeeModel>.from(
//   //         jsonDecode(res.body)['data']
//   //             .map((employee) => EmployeeModel.fromJson(employee)),
//   //       );

//   //       // Filter hanya data employee dengan userId yang sama
//   //       return employees
//   //           .where((emp) => emp.userId.toString() == userId)
//   //           .toList();
//   //     }
//   //     throw jsonDecode(res.body)['message'];
//   //   } catch (e) {
//   //     rethrow;
//   //   }
//   // }

//   Future<EmployeeModel?> getEmployeeById(int employeeId) async {
//     try {
//       final token =
//           await AuthService().getToken(); // Ambil token jika diperlukan

//       final res = await http.get(
//         Uri.parse(
//             '$baseUrl/employees?page=1&limit=10'), // Gunakan endpoint yang ada
//         headers: {
//           'Authorization': token, // Jika API memerlukan autentikasi
//         },
//       );

//       // Print response untuk memeriksa data yang diterima
//       print('Status code: ${res.statusCode}');
//       print('Response body: ${res.body}');

//       if (res.statusCode == 200) {
//         List<dynamic> data = jsonDecode(res.body)['data'];

//         // Filter karyawan berdasarkan employeeId
//         Map<String, dynamic>? employeeData = data.firstWhere(
//           (employee) => employee['idEmployee'] == employeeId,
//           orElse: () => null,
//         );

//         if (employeeData != null) {
//           return EmployeeModel.fromJson(employeeData);
//         } else {
//           print('Employee not found');
//           return null; // Jika employee tidak ditemukan
//         }
//       } else {
//         throw jsonDecode(res.body)['message'];
//       }
//     } catch (e) {
//       print('Error: $e');
//       rethrow;
//     }
//   }
// }