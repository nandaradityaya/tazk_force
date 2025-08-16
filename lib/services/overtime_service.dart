import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/overtime_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/shared_values.dart'; // Untuk mengambil token otentikasi

class OvertimeService {
  Future<List<OvertimeModel>?> fetchOvertimes() async {
    try {
      // Mengambil token menggunakan AuthService
      final token = await AuthService().getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/overtimes'), // Endpoint API lembur
        headers: {
          'Authorization': token, // Tambahkan token ke dalam header
        },
      );
      // print('Response status: ${response.statusCode}');
      // print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        // Parsing JSON response
        final data = jsonDecode(response.body);
        List<dynamic> overtimeList = data['data'];

        // Mengubah list ke dalam bentuk OvertimeModel
        return overtimeList
            .map((json) => OvertimeModel.fromJson(json))
            .toList();
      } else if (response.statusCode == 404) {
        // Jika 404, kembalikan null untuk menunjukkan tidak ada data
        return null;
      } else {
        // Jika status code bukan 200, tampilkan pesan error dari response body
        throw jsonDecode(response.body)['message'];
      }
    } catch (e) {
      // Menangani error lain
      print('Error in createOvertime: $e');
      rethrow;
    }
  }

  Future<void> createOvertime(
      OvertimeModel overtime, PlatformFile? file) async {
    try {
      final token = await AuthService().getToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/overtimes'),
      );

      request.headers['Authorization'] = token;

      // Tambahkan data form dari OvertimeModel
      request.fields.addAll(
        overtime.toJson().map((key, value) => MapEntry(key, value.toString())),
      );

      // Tambahkan attachment jika ada
      if (file != null && file.path != null) {
        final mimeType = lookupMimeType(file.path!);
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment', // Pastikan sesuai nama field backend
              file.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('File tidak memiliki MIME type yang valid');
        }
      }

      final streamedResponse = await request.send();
      final responseString = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode != 201) {
        throw jsonDecode(responseString)['message'] ?? 'Gagal membuat lembur';
      }
    } catch (e) {
      print('Error in createOvertime: $e');
      rethrow;
    }
  }

  Future<void> approveOvertime(String idOvertime) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.put(
        Uri.parse('$baseUrl/overtimes/approve/$idOvertime'),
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
        // print('Overtime approved successfully');
      } else {
        // print(
        //     'Error: Failed to approve overtime. Status code: ${res.statusCode}');
        // print('Response body: $responseString');
        throw Exception('Failed to approve overtime');
      }
    } catch (e) {
      print('Error saat mengirim request: $e');
      rethrow;
    }
  }

  Future<void> rejectOvertime(String idOvertime) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.put(
        Uri.parse('$baseUrl/overtimes/approve/$idOvertime'),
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
        print('Overtime rejected successfully');
      } else {
        print(
            'Error: Failed to reject overtime. Status code: ${res.statusCode}');
        throw Exception('Failed to reject overtime');
      }
    } catch (e) {
      print('Error saat mengirim request: $e');
      rethrow;
    }
  }
}
