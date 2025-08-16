import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/work_order_comment_model.dart';
import 'package:tazk_force/models/work_order_model.dart';
import 'package:tazk_force/models/work_order_participant_model.dart';
import 'package:tazk_force/models/workorder_type_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_values.dart';

class WorkOrderService {
  Future<List<WorkorderModel>> fetchWorkOrders() async {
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
      Uri.parse('$baseUrl/workorders/employee/$idEmployee'),
      headers: {
        'Authorization': token,
      },
    );

    // print('Status code: ${response.statusCode}');
    // print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List<dynamic> data = jsonData['data'];
      return data.map((item) => WorkorderModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load work order data');
    }
  }

  Future<void> createWorkOrder(Map<String, dynamic> workOrderData) async {
    final token = await AuthService().getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/workorders'),
      headers: {
        'Authorization': token,
        'Content-Type': 'application/json',
      },
      body: json.encode(workOrderData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create work order');
    }
  }

  Future<void> updateWorkOrderProgress(int idWorkorder, int realisasi) async {
    final token = await AuthService().getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/workorders/update-progress/$idWorkorder'),
      headers: {
        'Authorization': token,
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'realisasi': realisasi,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update work order progress');
    }
  }

  Future<List<WorkOrderComment>> fetchWorkOrderComments() async {
    try {
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/workorder-comments'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final comments = body['data']['comments'] as List;
        print(comments);
        return comments
            .map((comment) => WorkOrderComment.fromJson(comment))
            .toList();
      } else {
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addComment(WorkOrderComment comment, PlatformFile? file) async {
    try {
      final token = await AuthService().getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/workorder-comments'),
      );

      // Menambahkan header
      request.headers['Authorization'] = token;

      // Menambahkan fields dari komentar
      request.fields.addAll(
        comment.toJson().map((key, value) => MapEntry(key, value.toString())),
      );

      // Menambahkan file attachment jika ada
      if (file != null) {
        // Tentukan MIME type dari file
        final mimeType = lookupMimeType(file.path!);

        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment', // Nama field untuk file di backend
              file.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('File tidak memiliki MIME type yang valid');
        }
      }

      // Kirim request
      final res = await request.send();
      final responseString = await res.stream.bytesToString();

      if (res.statusCode == 200 || res.statusCode == 201) {
        // print('Comment added successfully');
      } else {
        print('Error: Failed to add comment. Status code: ${res.statusCode}');
        // print('Response body: $responseString'); // Log isi respons server
        throw Exception('Failed to add comment');
      }
    } catch (e) {
      print('Error saat mengirim request: $e');
      rethrow;
    }
  }

  Future<void> assignWorkOrder(Map<String, dynamic> workOrderData) async {
    final token = await AuthService().getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/workorders/assign'),
      headers: {
        'Authorization': token,
        'Content-Type': 'application/json',
      },
      body: json.encode(workOrderData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create work order');
    }
  }

  Future<List<WorkorderParticipantModel>> fetchParticipant(
      int idWorkorder) async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/workorder/$idWorkorder'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      print("Pesan: $res");

      if (res.statusCode == 200) {
        return List<WorkorderParticipantModel>.from(jsonDecode(res.body)['data']
            .map((team) => WorkorderParticipantModel.fromJson(team))).toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateWorkOrder(WorkorderModel workorder) async {
    final token = await AuthService().getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/workorders/${workorder.idWorkorder}'),
      headers: {
        'Authorization': token,
        'Content-Type': 'application/json',
      },
      body: json.encode(workorder.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update work order');
    }
  }

  Future<List<WorkorderTypeModel>> fetchWorkorderType() async {
    try {
      // Ambil token untuk otentikasi
      final token = await AuthService().getToken();

      // Request ke API untuk mendapatkan daftar workorder types
      final res = await http.get(
        Uri.parse('$baseUrl/workorders/types'),
        headers: {
          'Authorization': token, // Kirim token di header untuk otentikasi
        },
      );

      if (res.statusCode == 200) {
        // Jika status code 200, parse response dan return daftar type
        final data = jsonDecode(res.body)['data']['workorders'];
        print("wo type");
        print(data);
        return List<WorkorderTypeModel>.from(
            data.map((type) => WorkorderTypeModel.fromJson(type))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        final errorMessage = jsonDecode(res.body)['message'] ?? 'Unknown error';
        throw Exception('Error: $errorMessage');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      print('Error occurred: $e');
      rethrow;
    }
  }
}
