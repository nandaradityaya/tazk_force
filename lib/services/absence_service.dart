import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/check_point_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/services/auth_service.dart'; // Untuk mengambil token
import 'package:path/path.dart';

class AbsenceService {
  Future<List<AbsenceModel>> getAbsences() async {
    try {
      final token =
          await AuthService().getToken(); // Ambil token dari AuthService

      final res = await http.get(
        Uri.parse('$baseUrl/absences/all'), // Sesuaikan endpoint API
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        // Misalkan responsnya adalah objek dengan key 'data' yang berisi list
        final Map<String, dynamic> jsonResponse = jsonDecode(res.body);
        // Gantilah 'data' dengan key yang sesuai
        final List<dynamic> absencesJson = jsonResponse['data'];

        return absencesJson.map((json) => AbsenceModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load absences');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<AbsenceData>> getDetailAbsence() async {
    try {
      final token = await AuthService().getToken();

      // Mengambil data employee yang sedang login
      final employee = await fetchEmployeeData();
      if (employee == null) {
        throw Exception('Employee data not found');
      }
      final idEmployee = employee.idEmployee;

      // Mengambil tanggal hari ini dalam format yyyy-MM-dd
      final today = DateTime.now();
      final formattedDate =
          "${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

      final res = await http.get(
        Uri.parse('$baseUrl/absences/detail-absen/$idEmployee/$formattedDate'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(res.body);

        // Ambil array data dan konversi ke list AbsenceData
        final List<dynamic> absencesJson = jsonResponse['data'];
        return absencesJson.map((json) => AbsenceData.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load absence detail');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<CheckPointModel>> getCheckPoints(String date) async {
    try {
      final token = await AuthService().getToken();

      final res = await http.get(
        Uri.parse('$baseUrl/absences/check-point-date/$date'),
        headers: {
          'Authorization': token,
        },
      );

      if (res.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(res.body);
        final List<dynamic> checkpointsJson = jsonResponse['data'];

        return checkpointsJson
            .map((json) => CheckPointModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load checkpoints');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> checkIn({
    required int employeeId,
    required DateTime absenceDate,
    required DateTime checkIn,
    required double latitude,
    required double longitude,
    required int officeId,
    required XFile photoIn, // Gunakan XFile untuk gambar
    required String status,
  }) async {
    final token = await AuthService().getToken();
    final url = Uri.parse('$baseUrl/absences/check-in');

    try {
      // Gunakan MultipartRequest untuk mengirim data termasuk gambar
      var request = http.MultipartRequest('POST', url)
        ..headers['Authorization'] = token
        ..headers['Content-Type'] = 'multipart/form-data'
        ..fields['employeeId'] = employeeId.toString()
        ..fields['absenceDate'] = absenceDate.toIso8601String()
        ..fields['checkIn'] = checkIn.toIso8601String()
        ..fields['checkOut'] = '' // kosongkan untuk check-in
        ..fields['latitude'] = latitude.toString()
        ..fields['longitude'] = longitude.toString()
        ..fields['officeId'] = officeId.toString()
        ..fields['status'] = status;

      // Tentukan MIME type
      var photoFile = await http.MultipartFile.fromPath(
        'photoIn',
        photoIn.path,
        filename: basename(photoIn.path),
        contentType: MediaType('image', 'jpeg'), // atau 'image/png' jika PNG
      );
      request.files.add(photoFile);

      // Kirim request dan tangani responsenya
      var response = await request.send();

      if (response.statusCode == 200) {
        // print("Check-in berhasil");
      } else {
        // Tambahkan ini untuk mendapatkan detail dari respons error
        final responseData = await response.stream.bytesToString();
        // print("Status Code: ${response.statusCode}");
        // print("Response Body: $responseData");
        throw Exception("Failed to check in: $responseData");
      }
    } catch (e) {
      throw Exception('Check-in error: $e');
    }
  }

  Future<void> checkOut({
    required int employeeId,
    required int idAbsence,
    required DateTime checkOut,
    required double latitude,
    required double longitude,
    required XFile photoOut, // Gunakan XFile untuk gambar
  }) async {
    final token = await AuthService().getToken();
    final url = Uri.parse('$baseUrl/absences/check-out/$idAbsence');

    try {
      // Gunakan MultipartRequest untuk mengirim data termasuk gambar
      var request = http.MultipartRequest('PUT', url)
        ..headers['Authorization'] = token
        ..fields['employeeId'] = employeeId.toString()
        ..fields['checkOut'] = checkOut.toIso8601String()
        ..fields['latitude'] = latitude.toString()
        ..fields['longitude'] = longitude.toString();

      // Tentukan MIME type untuk gambar
      var photoFile = await http.MultipartFile.fromPath(
        'photoOut',
        photoOut.path,
        filename: basename(photoOut.path),
        contentType: MediaType('image', 'jpeg'), // atau 'image/png' jika PNG
      );
      request.files.add(photoFile);

      // Kirim request dan tangani responsenya
      var response = await request.send();

      if (response.statusCode == 200) {
        // print("Check-out berhasil");
      } else {
        // Dapatkan detail dari respons error
        final responseData = await response.stream.bytesToString();
        // print("Status Code: ${response.statusCode}");
        // print("Response Body: $responseData");
        throw Exception("Failed to check out: $responseData");
      }
    } catch (e) {
      throw Exception('Check-out error: $e');
    }
  }

  Future<void> checkOutExpress({
    required int employeeId,
    required DateTime absenceDate,
    required DateTime checkOut,
    required double latitude,
    required double longitude,
    required XFile photoOut,
  }) async {
    final token = await AuthService().getToken();
    final url = Uri.parse('$baseUrl/absences/check-out-express');

    try {
      // Gunakan MultipartRequest untuk mengirim data termasuk gambar
      var request = http.MultipartRequest('POST', url)
        ..headers['Authorization'] = token
        ..headers['Content-Type'] = 'multipart/form-data'
        ..fields['employeeId'] = employeeId.toString()
        ..fields['absenceDate'] = absenceDate.toIso8601String()
        ..fields['checkOut'] = checkOut.toIso8601String()
        ..fields['latitude'] = latitude.toString()
        ..fields['longitude'] = longitude.toString();

      // Tentukan MIME type
      var photoFile = await http.MultipartFile.fromPath(
        'photoOut',
        photoOut.path,
        filename: basename(photoOut.path),
        contentType: MediaType('image', 'jpeg'), // atau 'image/png' jika PNG
      );
      request.files.add(photoFile);

      // Kirim request dan tangani responsenya
      var response = await request.send();

      if (response.statusCode == 200) {
        // print("Check-in berhasil");
      } else {
        // Tambahkan ini untuk mendapatkan detail dari respons error
        final responseData = await response.stream.bytesToString();
        // print("Status Code: ${response.statusCode}");
        // print("Response Body: $responseData");
        throw Exception("Failed to check in: $responseData");
      }
    } catch (e) {
      throw Exception('Check-out error: $e');
    }
  }

  Future<void> checkPoint(
      {required int employeeId,
      required int idAbsence,
      required DateTime checkPoint,
      required double latitude,
      required double longitude,
      required XFile photoCheck, // Gunakan XFile untuk gambar
      required String description}) async {
    final token = await AuthService().getToken();
    final url = Uri.parse('$baseUrl/absences/check-point-add/$idAbsence');

    try {
      // print('Employee ID: $employeeId');
      // print('Check Point: ${checkPoint.toIso8601String()}');
      // print('Latitude: $latitude');
      // print('Longitude: $longitude');
      // print('Description: $description');
      // Gunakan MultipartRequest untuk mengirim data termasuk gambar
      var request = http.MultipartRequest('PUT', url)
        ..headers['Authorization'] = token
        ..fields['employeeId'] = employeeId.toString()
        ..fields['checkPoint'] = checkPoint.toIso8601String()
        ..fields['latitude'] = latitude.toString()
        ..fields['longitude'] = longitude.toString()
        ..fields['description'] = description;

      // Tentukan MIME type untuk gambar
      var photoFile = await http.MultipartFile.fromPath(
        'photoCheck',
        photoCheck.path,
        filename: basename(photoCheck.path),
        contentType: MediaType('image', 'jpeg'), // atau 'image/png' jika PNG
      );
      request.files.add(photoFile);

      // Kirim request dan tangani responsenya
      var response = await request.send();

      if (response.statusCode == 200) {
        // print("Check-point berhasil");
      } else {
        // Dapatkan detail dari respons error
        final responseData = await response.stream.bytesToString();
        // print("Status Code: ${response.statusCode}");
        // print("Response Body: $responseData");
        throw Exception("Failed to check point: $responseData");
      }
    } catch (e) {
      throw Exception('Check-point error: $e');
    }
  }

  Future<AbsenceModel?> getLastAbsence(int employeeId) async {
    final token = await AuthService().getToken();
    final url =
        Uri.parse('$baseUrl/absences?employeeId=$employeeId&limit=1&sort=desc');

    try {
      final response = await http.get(url, headers: {'Authorization': token});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        if (data.isNotEmpty) {
          return AbsenceModel.fromJson(data[0]); // Get the latest record
        }
      } else {
        throw Exception('Failed to load last absence');
      }
    } catch (e) {
      throw Exception('Error fetching last absence: $e');
    }
    return null;
  }

  Future<void> submitAbsenceRevision(
    int idAbsence,
    String absenceDate,
    String checkIn,
    String checkOut,
    String description,
    PlatformFile? file, // Tambahkan parameter file
  ) async {
    try {
      final token = await AuthService().getToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/revisions'),
      );
      request.headers['Authorization'] = token;

      request.fields.addAll({
        'idAbsence': idAbsence.toString(),
        'absenceDate': absenceDate,
        'checkIn': checkIn,
        'checkOut': checkOut,
        'description': description,
      });

      // Tambahkan file jika ada
      if (file != null) {
        final mimeType = lookupMimeType(file.path!);
        if (mimeType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment',
              file.path!,
              contentType: MediaType.parse(mimeType),
            ),
          );
        } else {
          throw Exception('File tidak memiliki MIME type yang valid');
        }
      }

      final res = await request.send();
      final responseString = await res.stream.bytesToString();

      if (res.statusCode != 200) {
        throw Exception('Gagal mengirim revisi absensi');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
