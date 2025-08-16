import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/task_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/services/auth_service.dart'; // To get the token

class TaskService {
  Future<List<TaskModel>> getTasks() async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/taskEmployee'), // Adjust the endpoint accordingly
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        List<dynamic> body = jsonDecode(res.body);
        List<TaskModel> tasks =
            body.map((json) => TaskModel.fromJson(json)).toList();

        // Sort tasks by activityTime in descending order
        tasks.sort((a, b) => DateTime.parse(b.activityTime)
            .compareTo(DateTime.parse(a.activityTime)));

        return tasks;
      } else {
        throw jsonDecode(res.body)['message'];
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> postTaskEmployee(TaskModel taskEmployee, File? file) async {
    try {
      final token = await AuthService().getToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/taskEmployee'),
      );

      request.headers['Authorization'] = token;

      // Mengonversi taskEmployee ke Map<String, String>
      request.fields.addAll(
        taskEmployee
            .toJson()
            .map((key, value) => MapEntry(key, value.toString())),
      );

      // Menambahkan file evidence jika ada
      if (file != null) {
        // Tentukan MIME type dari file
        final mimeType = lookupMimeType(file.path!);

        // Pastikan file memiliki MIME type yang valid
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'evidence', // Nama field di backend
              file.path!,
              contentType: MediaType.parse(mimeType), // Tentukan MIME type
            ),
          );
        } else {
          throw Exception('File tidak memiliki MIME type yang valid');
        }
      }

      final res = await request.send();
      final responseString =
          await res.stream.bytesToString(); // Dapatkan response body

      if (res.statusCode == 201) {
        // print('Task employee created successfully');
      } else {
        print(
            'Error: Failed to create task employee. Status code: ${res.statusCode}');
        // print('Response body: $responseString'); // Log isi respons server
        throw Exception('Failed to create task employee');
      }
    } catch (e) {
      print('Error saat mengirim request: $e');
      rethrow;
    }
  }

  Future<void> updateTaskEmployee(
      int id, TaskModel taskEmployee, File? file) async {
    try {
      final token = await AuthService().getToken();
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse(
            '$baseUrl/taskEmployee/$id'), // Assuming the URL ends with the task ID
      );

      request.headers['Authorization'] = token;

      // Convert TaskModel to Map<String, String>
      request.fields.addAll(
        taskEmployee
            .toJson()
            .map((key, value) => MapEntry(key, value.toString())),
      );

      // Add file evidence if present
      if (file != null) {
        final mimeType = lookupMimeType(file.path!);
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'evidence',
              file.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('File does not have a valid MIME type');
        }
      }

      final res = await request.send();
      final responseString = await res.stream.bytesToString();

      if (res.statusCode == 200) {
        // print('Task employee updated successfully');
      } else {
        print(
            'Error: Failed to update task employee. Status code: ${res.statusCode}');
        // print('Response body: $responseString'); // Log server response
        throw Exception('Failed to update task employee');
      }
    } catch (e) {
      // print('Error while sending request: $e');
      rethrow;
    }
  }
}
