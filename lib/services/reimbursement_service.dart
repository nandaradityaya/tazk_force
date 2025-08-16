import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/reimbursement_model.dart';
import 'package:tazk_force/models/reimbursement_type_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'auth_service.dart'; // For token

class ReimbursementService {
  Future<List<ReimbursementModel>> fetchReimbursement() async {
    try {
      final token = await AuthService().getToken();
      final res = await http.get(
        Uri.parse('$baseUrl/reimburses'),
        headers: {
          'Authorization': token, // Send token for authorization
        },
      );

      print("fetch reimburse: $res");

      if (res.statusCode == 200) {
        return List<ReimbursementModel>.from(jsonDecode(res.body)['data'].map(
                (reimbursement) => ReimbursementModel.fromJson(reimbursement)))
            .toList();
      }
      throw jsonDecode(res.body)['message'];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ReimbursementTypeModel>> fetchReimbursementType() async {
    try {
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/reimburses/type'),
        headers: {
          'Authorization': token, // Kirim token di header untuk otentikasi
        },
      );

      if (res.statusCode == 200) {
        // Parse response dan return daftar type
        final data = jsonDecode(res.body)['data'];
        return List<ReimbursementTypeModel>.from(
            data.map((type) => ReimbursementTypeModel.fromJson(type))).toList();
      } else {
        // Jika status code bukan 200, lempar error dengan pesan dari API
        throw Exception('Error: ${jsonDecode(res.body)['message']}');
      }
    } catch (e) {
      // Menangani error dan melempar kembali error tersebut
      rethrow;
    }
  }

  Future<bool> createReimbursement({
    required String dateReimburse,
    required int reimburseTypeId,
    required double amount,
    required String description,
    PlatformFile? attachment, // Add the attachment parameter
    PlatformFile? attachment2,
    PlatformFile? attachment3,
  }) async {
    try {
      final token = await AuthService().getToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/reimburses'),
      );
      request.headers['Authorization'] = token;

      // Add form fields to the request
      request.fields.addAll({
        'dateReimburse': dateReimburse,
        'reimburseTypeId': reimburseTypeId.toString(),
        'amount': amount.toString(),
        'description': description,
      });

      // Add attachment attachment if provided
      if (attachment != null) {
        // Determine the MIME type of the attachment
        final mimeType = lookupMimeType(attachment.path!);

        // Ensure the file has a valid MIME type
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment', // The field name expected by the backend
              attachment.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('attachment does not have a valid MIME type');
        }
      }
      if (attachment2 != null) {
        // Determine the MIME type of the attachment
        final mimeType = lookupMimeType(attachment2.path!);

        // Ensure the file has a valid MIME type
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment2', // The field name expected by the backend
              attachment2.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('attachment does not have a valid MIME type');
        }
      }

      if (attachment3 != null) {
        // Determine the MIME type of the attachment
        final mimeType = lookupMimeType(attachment3.path!);

        // Ensure the file has a valid MIME type
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment3', // The field name expected by the backend
              attachment3.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('attachment does not have a valid MIME type');
        }
      }
      // print('Headers: ${request.headers}');
      // print('Fields: ${request.fields}');
      for (var file in request.files) {
        // print('File field: ${file.field}');
        // print('File name: ${file.filename}');
        // print('File contentType: ${file.contentType}');
      }
      // Send the request
      final res = await request.send();
      final responseString = await res.stream.bytesToString();

      if (res.statusCode == 200 || res.statusCode == 201) {
        return true; // Reimbursement created successfully
      } else {
        print(
            'Error: Failed to create reimbursement. Status code: ${res.statusCode}');
        print('Response body: $responseString');
        throw Exception('Failed to create reimbursement');
      }
    } catch (e) {
      // print('Error during request: $e');
      rethrow;
    }
  }

  // Future<bool> createReimbursement({
  //   required String dateReimburse,
  //   required int reimburseTypeId,
  //   required double amount,
  //   required String description,
  //   PlatformFile? attachment,
  //   PlatformFile? attachment2,
  //   PlatformFile? attachment3,
  // }) async {
  //   try {
  //     final token = await AuthService().getToken();

  //     final request = http.MultipartRequest(
  //       'POST',
  //       Uri.parse('$baseUrl/reimburses'),
  //     );
  //     request.headers['Authorization'] = 'Bearer $token';

  //     // Add form fields
  //     request.fields.addAll({
  //       'dateReimburse': dateReimburse,
  //       'reimburseTypeId': reimburseTypeId.toString(),
  //       'amount': amount.toString(),
  //       'description': description,
  //     });

  //     // Helper to add attachment
  //     Future<void> addFile(String fieldName, PlatformFile file) async {
  //       if (file.path == null) {
  //         throw Exception('File path is null for $fieldName');
  //       }

  //       final mimeType = lookupMimeType(file.path!);
  //       if (mimeType == null) {
  //         throw Exception('MIME type tidak dikenali untuk file $fieldName');
  //       }

  //       final fileObject = File(file.path!);
  //       if (await fileObject.exists()) {
  //         request.files.add(
  //           await http.MultipartFile.fromPath(
  //             fieldName,
  //             file.path!,
  //             contentType: MediaType.parse(mimeType),
  //             filename: file.name,
  //           ),
  //         );
  //       } else {
  //         throw Exception(
  //             'File $fieldName tidak ditemukan di path: ${file.path}');
  //       }
  //     }

  //     // Tambahkan file satu per satu
  //     if (attachment != null) {
  //       await addFile('attachment', attachment);
  //     }
  //     if (attachment2 != null) {
  //       await addFile('attachment2', attachment2);
  //     }
  //     if (attachment3 != null) {
  //       await addFile('attachment3', attachment3);
  //     }

  //     // Debug log sebelum kirim
  //     print('Headers: ${request.headers}');
  //     print('Fields: ${request.fields}');
  //     for (var file in request.files) {
  //       print('File field: ${file.field}');
  //       print('File name: ${file.filename}');
  //       print('File contentType: ${file.contentType}');
  //     }

  //     // Kirim request
  //     final res = await request.send();
  //     final responseString = await res.stream.bytesToString();

  //     if (res.statusCode == 200 || res.statusCode == 201) {
  //       return true;
  //     } else {
  //       print(
  //           'Error: Failed to create reimbursement. Status code: ${res.statusCode}');
  //       print('Response body: $responseString');
  //       print('Token: $token');
  //       throw Exception('Failed to create reimbursement');
  //     }
  //   } catch (e) {
  //     print('Error during request: $e');
  //     rethrow;
  //   }
  // }
}
