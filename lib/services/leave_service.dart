import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/leave_model.dart';
import 'package:tazk_force/models/leave_type_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/services/auth_service.dart'; // Digunakan untuk mengambil token

class LeaveService {
  Future<List<LeaveModel>?> getLeaves() async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/leaves/all'), // Endpoint sesuaikan dengan API
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Misalkan responsnya adalah objek dengan key 'data' yang berisi list
        final Map<String, dynamic> jsonResponse = jsonDecode(res.body);
        // Gantilah 'data' dengan key yang sesuai
        final List<dynamic> leavesJson = jsonResponse['data'];

        return leavesJson.map((json) => LeaveModel.fromJson(json)).toList();
      } else if (res.statusCode == 404) {
        // Jika 404, kembalikan null untuk menunjukkan tidak ada data
        return null;
      } else {
        throw jsonDecode(res.body)['message'];
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<String> fetchAttachment(String attachmentId) async {
    try {
      // Assuming baseUrl is defined in your shared values
      final response = await http.get(
        Uri.parse('$baseUrl/uploads/$attachmentId'), // Update based on your API
      );

      if (response.statusCode == 200) {
        // Assuming the response body contains the image URL or data you need
        return jsonDecode(
            response.body)['url']; // Adjust this based on your API response
      } else {
        throw Exception('Failed to load attachment: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Error fetching attachment: $e');
    }
  }

  // Method untuk mengajukan cuti
  Future<void> submitLeave(LeaveModel leave, PlatformFile? file) async {
    try {
      final token = await AuthService().getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/leaves'),
      );
      request.headers['Authorization'] = token;

      // Mengonversi taskEmployee ke Map<String, String>
      request.fields.addAll(
        leave.toJson().map((key, value) => MapEntry(key, value.toString())),
      );

      // Menambahkan file attachment jika ada
      if (file != null) {
        // Tentukan MIME type dari file
        final mimeType = lookupMimeType(file.path!);

        // Pastikan file memiliki MIME type yang valid
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment', // Nama field di backend
              file.path!,
              contentType: MediaType.parse(mimeType), // Tentukan MIME type
            ),
          );
        } else {
          throw Exception('File tidak memiliki MIME type yang valid');
        }
      }

      // print('Headers: ${request.headers}');
      // print('Fields: ${request.fields}');
      // for (var file in request.files) {
      //   print('File field: ${file.field}');
      //   print('File name: ${file.filename}');
      //   print('File contentType: ${file.contentType}');
      // }

      final res = await request.send();
      final responseString =
          await res.stream.bytesToString(); // Dapatkan response body

      if (res.statusCode == 201) {
        // print('Leave created successfully');
      } else {
        // print('Error: Failed to create leave. Status code: ${res.statusCode}');
        // print('Response body: $responseString'); // Log isi respons server
        throw Exception('Failed to create leave');
      }
    } catch (e) {
      // print('Error saat mengirim request: $e');
      rethrow;
    }
  }

  Future<void> approveLeave(String idLeave) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.put(
        Uri.parse('$baseUrl/leaves/approve/$idLeave'),
        headers: {
          'Authorization': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'isApprove': 1,
          'isApproveOn': DateTime.now().toIso8601String(), // Tanggal saat ini
        }),
      );

      final responseString = res.body;
      if (res.statusCode == 200) {
        // print('Leave approved successfully');
      } else {
        // print('Error: Failed to approve leave. Status code: ${res.statusCode}');
        // print('Response body: $responseString');
        throw Exception('Failed to approve leave');
      }
    } catch (e) {
      // print('Error saat mengirim request: $e');
      rethrow;
    }
  }

  Future<void> rejectLeave(String idLeave) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.put(
        Uri.parse('$baseUrl/leaves/approve/$idLeave'),
        headers: {
          'Authorization': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'isApprove': 2,
          'isApproveOn': DateTime.now().toIso8601String(), // Tanggal saat ini
        }),
      );

      if (res.statusCode == 200) {
        // print('Leave rejected successfully');
      } else {
        // print('Error: Failed to reject leave. Status code: ${res.statusCode}');
        throw Exception('Failed to reject leave');
      }
    } catch (e) {
      // print('Error saat mengirim request: $e');
      rethrow;
    }
  }

  Future<List<LeaveTypeModel>> fetchLeaveType() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      // Request ke API untuk mendapatkan daftar kantor
      final res = await http.get(
        Uri.parse('$baseUrl/leave-type'),
        headers: {
          'Authorization': token, // Kirim token di header untuk otentikasi
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan return daftar type
        final data = jsonDecode(res.body)['data'];
        return List<LeaveTypeModel>.from(
            data.map((type) => LeaveTypeModel.fromJson(type))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }
}
