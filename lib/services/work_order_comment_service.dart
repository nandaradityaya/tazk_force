// import 'package:file_picker/file_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:http_parser/http_parser.dart';
// import 'package:mime/mime.dart';
// import 'package:tazk_force/models/work_order_comment_model.dart';
// import 'package:tazk_force/services/auth_service.dart';
// import 'package:tazk_force/shared/shared_values.dart';

// class WorkOrderCommentService {
//   Future<void> addComment(WorkOrderComment comment, PlatformFile? file) async {
//     try {
//       final token = await AuthService().getToken();
//       final request = http.MultipartRequest(
//         'POST',
//         Uri.parse('$baseUrl/workorder-comments'),
//       );

//       // Menambahkan header
//       request.headers['Authorization'] = token;

//       // Menambahkan fields dari komentar
//       request.fields.addAll(
//         comment.toJson().map((key, value) => MapEntry(key, value.toString())),
//       );

//       // Menambahkan file attachment jika ada
//       if (file != null) {
//         // Tentukan MIME type dari file
//         final mimeType = lookupMimeType(file.path!);

//         if (mimeType != null) {
//           request.files.add(
//             await http.MultipartFile.fromPath(
//               'attachment', // Nama field untuk file di backend
//               file.path!,
//               contentType: MediaType.parse(mimeType),
//             ),
//           );
//         } else {
//           throw Exception('File tidak memiliki MIME type yang valid');
//         }
//       }

//       // Kirim request
//       final res = await request.send();
//       final responseString = await res.stream.bytesToString();

//       if (res.statusCode == 200 || res.statusCode == 201) {
//         print('Comment added successfully');
//       } else {
//         print('Error: Failed to add comment. Status code: ${res.statusCode}');
//         print('Response body: $responseString'); // Log isi respons server
//         throw Exception('Failed to add comment');
//       }
//     } catch (e) {
//       print('Error saat mengirim request: $e');
//       rethrow;
//     }
//   }
// }
