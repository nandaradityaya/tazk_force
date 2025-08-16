import 'dart:io';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:lottie/lottie.dart';
import 'package:maps_toolkit/maps_toolkit.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/shared/facedetection/google_ml_kit.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/absence/absence_checkout_success_page.dart';
import 'package:tazk_force/ui/pages/absence/absence_page.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CameraCheckOutPage extends StatefulWidget {
  const CameraCheckOutPage({super.key});

  @override
  State<CameraCheckOutPage> createState() => _State();
}

class _State extends State<CameraCheckOutPage> with TickerProviderStateMixin {
  //set face detection
  FaceDetector faceDetector = GoogleMlKit.vision.faceDetector(
      FaceDetectorOptions(
          enableContours: true,
          enableClassification: true,
          enableTracking: true,
          enableLandmarks: true));

  List<CameraDescription>? cameras;
  CameraController? controller;
  XFile? image;
  bool isBusy = false;
  bool isCheckOutProgress = false;
  double dLat = 0.0, dLong = 0.0;
  bool isLoading = false;
  EmployeeModel? employee;
  String strAlamat = "";
  final AbsenceService _absenceService = AbsenceService();
  bool isCheckedIn = false;
  bool isCheckedPoint = false;
  bool isCheckedOut = false;
  AbsenceModel? todayAbsence;
  final DateTime now = DateTime.now();
  double distanceAlert = 0.0;

  @override
  void initState() {
    super.initState();
    loadEmployeeData().then((_) {
      updateDistanceAlert();
      checkTodayAttendance(); // Panggil setelah employee data dimuat
    });

    // Periksa status layanan lokasi dan izin lokasi
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();

      if (!isLocationEnabled ||
          permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Tampilkan dialog pengungkapan jika layanan lokasi nonaktif atau izin belum diberikan
        bool isAccepted = await showLocationDisclosureDialog(context);
        if (isAccepted) {
          // Jika pengguna menyetujui, lanjutkan meminta izin lokasi
          bool hasPermission = await handleLocationPermission();
          if (!hasPermission) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content:
                    Text("Izin lokasi diperlukan untuk menggunakan fitur ini."),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  "Pengungkapan lokasi ditolak. Fitur tidak dapat digunakan."),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    });

    // Muat kamera
    loadCamera();
  }

  //set open front camera device
  //if 1 front, if 0 rear
  loadCamera() async {
    cameras = await availableCameras();
    if (cameras != null) {
      controller = CameraController(cameras![1], ResolutionPreset.max);
      controller!.initialize().then((_) {
        if (!mounted) {
          return;
        }
        setState(() {});
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.camera_enhance_outlined,
              color: Colors.white,
            ),
            SizedBox(width: 10),
            Text("Ups, kamera tidak ditemukan!",
                style: TextStyle(color: Colors.white))
          ],
        ),
        backgroundColor: Colors.redAccent,
        shape: StadiumBorder(),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Widget _buildCameraPreview() {
    final isFrontCamera =
        controller!.description.lensDirection == CameraLensDirection.front;

    final cameraPreview = CameraPreview(controller!);

    // Jika kamera depan, flip horizontal
    if (isFrontCamera) {
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..rotateY(math.pi),
        child: cameraPreview,
      );
    } else {
      return cameraPreview;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    Size size = MediaQuery.of(context).size;

    //set loading
    showLoaderDialog(BuildContext context) {
      AlertDialog alert = AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor)),
            Container(
                margin: const EdgeInsets.only(left: 20),
                child: const Text("Mohon Tunggu...")),
          ],
        ),
      );
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return alert;
        },
      );
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Absensi',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              color: whiteColor,
              iconSize: 14,
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          backgroundColor: isDarkMode ? darkColor : primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          SizedBox(
              child: controller == null
                  ? const Center(
                      child: Text("Ups, kamera bermasalah!",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)))
                  : !controller!.value.isInitialized
                      ? const Center(child: CircularProgressIndicator())
                      : _buildCameraPreview()),
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Lottie.asset(
              "assets/face_id_ring.json",
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: size.width,
              height: 200,
              padding: const EdgeInsets.symmetric(horizontal: 30),
              decoration: BoxDecoration(
                color: isDarkMode ? darkColor : whiteColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Pindai wajah Anda untuk kehadiran.",
                    style: blackTextStyle.copyWith(
                      fontSize: 16,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: ClipOval(
                      child: Material(
                        color: primaryColor, // Button color
                        child: InkWell(
                          splashColor: primaryColor, // Splash color
                          onTap: () async {
                            final hasPermission =
                                await handleLocationPermission();
                            if (!hasPermission) return;

                            // Melanjutkan pengambilan gambar jika izin diberikan
                            try {
                              if (controller != null &&
                                  controller!.value.isInitialized) {
                                controller!.setFlashMode(FlashMode.off);
                                image = await controller!.takePicture();
                                setState(() {
                                  showLoaderDialog(context);
                                  final inputImage =
                                      InputImage.fromFilePath(image!.path);
                                  Platform.isAndroid
                                      ? processImage(inputImage)
                                      : Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  AbsencePage(image: image)));
                                });
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(
                                content: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      "Ups, kamera bermasalah!",
                                      style: TextStyle(color: Colors.white),
                                    )
                                  ],
                                ),
                                backgroundColor: Colors.redAccent,
                                shape: StadiumBorder(),
                                behavior: SnackBarBehavior.floating,
                              ));
                            }
                          },
                          child: const SizedBox(
                            width: 60,
                            height: 60,
                            child: Icon(
                              Icons.camera_enhance_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> showLocationDisclosureDialog(BuildContext context) async {
    return (await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.location_on,
                    size: 48.0,
                    color:
                        primaryColor, // Anda bisa mengubah warna sesuai keinginan
                  ),
                  const SizedBox(height: 16.0),
                  const Text(
                    "Izinkan Penggunaan Lokasi Anda",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  const Text(
                    "Work It mengumpulkan data lokasi untuk mengaktifkan fitur absensi berbasis lokasi. Data lokasi Anda digunakan untuk memastikan bahwa Anda berada di area yang diizinkan untuk melakukan check-in dan check-out. Data ini tidak akan dibagikan kepada pihak ketiga tanpa izin Anda.",
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/home');
                  },
                  child: Text(
                    'Tolak',
                    style: primaryTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: semibold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(true); // Pengguna menyetujui
                  },
                  child: Text(
                    'Setuju',
                    style: primaryTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: semibold,
                    ),
                  ),
                ),
              ],
            );
          },
        )) ??
        false; // Cast ke bool dan default false jika null
  }

  //permission location
  Future<bool> handleLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.location_off,
              color: Colors.white,
            ),
            SizedBox(width: 10),
            Text(
              "Layanan lokasi dinonaktifkan. Silakan aktifkan layanannya.",
              style: TextStyle(color: Colors.white),
            )
          ],
        ),
        backgroundColor: Colors.redAccent,
        shape: StadiumBorder(),
        behavior: SnackBarBehavior.floating,
      ));
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      // Tampilkan modal box untuk pengungkapan
      showLocationDisclosureDialog(context);
      return false;
    }

    return true;
  }

  Future<void> updateDistanceAlert() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    dLat = position.latitude;
    dLong = position.longitude;

    double calculatedDistance = _calculateDistance(
      LatLng(double.tryParse(employee?.latitude ?? '0.0') ?? 0.0,
          double.tryParse(employee?.longitude ?? '0.0') ?? 0.0),
      LatLng(dLat, dLong),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        distanceAlert = calculatedDistance;
      });
    });
  }

  Future<void> loadEmployeeData() async {
    setState(() {
      isLoading = true;
    });
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  Future<void> checkTodayAttendance() async {
    if (employee == null) return;

    setState(() => isLoading = true);
    try {
      List<AbsenceModel> absences = await _absenceService.getAbsences();
      todayAbsence = absences.lastWhere(
        (absence) =>
            absence.employeeId == employee!.idEmployee &&
            absence.absenceDate != null &&
            absence.absenceDate!.year == now.year &&
            absence.absenceDate!.month == now.month &&
            absence.absenceDate!.day == now.day,
        orElse: () => AbsenceModel(),
      );

      if (todayAbsence != null) {
        isCheckedIn = todayAbsence!.checkIn != null;
        isCheckedPoint = todayAbsence!.checkPoint != null;
        isCheckedOut = todayAbsence!.checkOut != null;

        // Jika sudah checkout, reset semua status absensi
        if (isCheckedOut) {
          isCheckedIn = false;
          isCheckedPoint = false;
          isCheckedOut = false;
        }
      } else {
        // Jika tidak ada data absensi hari ini
        isCheckedIn = false;
        isCheckedPoint = false;
        isCheckedOut = false;
      }

      // Cek apakah tanggal berubah, jika ya maka reset semua status
      DateTime nowDate = DateTime.now();
      if (todayAbsence != null &&
          todayAbsence!.absenceDate!.day != nowDate.day) {
        isCheckedIn = false;
        isCheckedPoint = false;
        isCheckedOut = false;
      }
    } catch (e) {
      print('Error loading today\'s absence status: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> getAddressFromLongLat(Position position) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    // print(placemarks);
    Placemark place = placemarks[0];
    setState(() {
      dLat = position.latitude; // Set latitude
      dLong = position.longitude; // Set longitude
      strAlamat =
          "${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}";
    });
  }

  Future<bool> getGeoLocationPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:
            Text("Layanan lokasi non-aktif. Silakan aktifkan layanan lokasi."),
        backgroundColor: Colors.redAccent,
      ));
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      // Tampilkan modal box untuk pengungkapan
      showLocationDisclosureDialog(context);
      return false;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    dLat = position.latitude;
    dLong = position.longitude;

    // Hitung jarak antara lokasi saat ini dengan lokasi karyawan
    double distance = SphericalUtil.computeDistanceBetween(
      LatLng(
        double.tryParse(employee?.latitude ?? '0.0') ?? 0.0,
        double.tryParse(employee?.longitude ?? '0.0') ?? 0.0,
      ),
      LatLng(dLat, dLong),
    ) as double;

    // if (distance > (employee?.radius ?? 0)) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text("You are outside that radius."),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return false;
    // }

    await getAddressFromLongLat(position); // Tetapkan alamat jika lokasi valid
    return true;
  }

  double _calculateDistance(LatLng start, LatLng end) {
    // Implement SphericalUtil.computeDistanceBetween or use another library for distance calculation
    return Geolocator.distanceBetween(
        start.latitude, start.longitude, end.latitude, end.longitude);
  }

  Future<File> compressImageTo1MB(XFile imageFile) async {
    const maxSizeInBytes = 1 * 1024 * 1024; // 1 MB in bytes
    int quality = 100; // Mulai dengan kualitas maksimal
    File compressedFile;

    do {
      final result = await FlutterImageCompress.compressWithFile(
        imageFile.path,
        minWidth: 800, // Dimensi minimal
        minHeight: 600, // Dimensi minimal
        quality: quality, // Kurangi kualitas secara iteratif
      );

      // Simpan hasil kompresi sementara
      compressedFile = File('${imageFile.path}_compressed.jpg')
        ..writeAsBytesSync(result!);

      // Kurangi kualitas untuk iterasi berikutnya jika file masih lebih besar dari 1 MB
      quality -= 5;
    } while (compressedFile.lengthSync() > maxSizeInBytes && quality > 10);

    return compressedFile;
  }

  double previousLeftEyeOpen = 0.0;
  double previousRightEyeOpen = 0.0;
  late int stableFrames = 0;
  int maxStableFrames = 10;

  Future<void> handleCheckOut(XFile imageFile) async {
    if (isCheckOutProgress) return;

    setState(() {
      isCheckOutProgress = true;
    });

    // Pastikan absensi hari ini valid
    if (todayAbsence == null ||
        todayAbsence!.idAbsence == null ||
        todayAbsence!.employeeId != employee!.idEmployee) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Absensi tidak ditemukan"),
            backgroundColor: Colors.red),
      );
      setState(() {
        isCheckOutProgress = false;
      });
      return;
    }

    await getGeoLocationPosition();

    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Mohon foto terlebih dahulu."),
            backgroundColor: Colors.red),
      );
      setState(() {
        isCheckOutProgress = false;
      });
      return;
    }

    // Validasi lokasi
    bool isLocationValid = await getGeoLocationPosition();
    if (!isLocationValid) {
      setState(() {
        isCheckOutProgress = false;
      });
      return;
    }

    showLoaderDialog(context);
    final compressedPhotoOut = await compressImageTo1MB(
        imageFile); // pastikan imageFile digunakan di sini

    try {
      // Proses check-out
      await _absenceService.checkOut(
        idAbsence: todayAbsence!.idAbsence!,
        employeeId: employee!.idEmployee!,
        checkOut: DateTime.now(),
        latitude: dLat,
        longitude: dLong,
        photoOut: XFile(compressedPhotoOut.path),
      );

      Navigator.pop(context); // Tutup loader
      setState(() {
        isCheckedOut = true; // Set status check-out ke true
        // Reset semua status untuk memungkinkan absensi kembali
        isCheckedIn = false;
        isCheckedPoint = false;
        isCheckedOut = false;
        isCheckOutProgress = false;
      });

      // Navigasi ke AbsenceCheckoutSuccessPage setelah check-out berhasil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => const AbsenceCheckoutSuccessPage()),
      );

      // Tampilkan Snackbar sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Check-out berhasil."),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      Navigator.pop(context); // Tutup loader
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Gagal check-out: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        isCheckOutProgress = false;
      });
    }
  }

  void showLoaderDialog(BuildContext context) {
    AlertDialog alert = AlertDialog(
      content: Row(
        children: [
          CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor)),
          Container(
            margin: const EdgeInsets.only(left: 20),
            child: const Text("Mohon tunggu..."),
          ),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  //face detection
  Future<void> processImage(InputImage inputImage) async {
    if (isBusy) return;
    isBusy = true;

    // Mengambil hasil deteksi wajah
    final faces = await faceDetector.processImage(inputImage);
    isBusy = false;

    if (mounted) {
      setState(() {
        Navigator.of(context).pop(true);
      });

      if (faces.isNotEmpty) {
        // Mengambil rotasi wajah dan landmark wajah untuk analisis lebih lanjut
        if (faces.length > 1) {
          // Jika lebih dari satu wajah terdeteksi
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.face_retouching_natural_outlined,
                  color: Colors.white,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Hanya satu wajah yang dapat dideteksi. Pastikan hanya wajah Anda yang terlihat!",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.redAccent,
            shape: StadiumBorder(),
            behavior: SnackBarBehavior.floating,
          ));
        } else {
          // Jika hanya satu wajah yang terdeteksi, lanjutkan proses
          for (Face face in faces) {
            final rotX = face.headEulerAngleX; // Rotasi kepala atas-bawah
            final rotY = face.headEulerAngleY; // Rotasi kepala kiri-kanan
            final rotZ = face.headEulerAngleZ; // Rotasi kepala miring

            // Mendapatkan landmark wajah, misalnya mata dan telinga
            final leftEye = face.landmarks[FaceLandmarkType.leftEye];
            final rightEye = face.landmarks[FaceLandmarkType.rightEye];
            final leftEar = face.landmarks[FaceLandmarkType.leftEar];

            final leftEyeOpen = face.leftEyeOpenProbability ?? 0.0;
            final rightEyeOpen = face.rightEyeOpenProbability ?? 0.0;
            final smilingProb = face.smilingProbability ?? 0.0;

            previousLeftEyeOpen = leftEyeOpen;
            previousRightEyeOpen = rightEyeOpen;

            // Memeriksa kestabilan mata terbuka
            if ((leftEyeOpen - previousLeftEyeOpen).abs() < 0.02 &&
                (rightEyeOpen - previousRightEyeOpen).abs() < 0.02) {
              stableFrames++;
            } else {
              stableFrames = 0; // Reset jika ada perubahan
            }

            print("Detection Face:");
            print("Left Eye Open: $leftEyeOpen");
            print("Right Eye Open: $rightEyeOpen");
            print("Smiling Probability: $smilingProb");
            print("Rotation X: $rotX");
            print("Rotation Y: $rotY");
            print("Rotation Z: $rotZ");
            print("stableFrames : $stableFrames");

            // Memeriksa apakah mata dan telinga ada dan seharusnya terlihat pada wajah asli
            if (leftEye != null && rightEye != null && leftEar != null) {
              final leftEyePos = leftEye.position;
              final rightEyePos = rightEye.position;
              final leftEarPos = leftEar.position;

              // Lakukan pengecekan apakah posisi landmark wajah ini valid untuk wajah manusia
              if (rotX != null && rotY != null && rotZ != null) {
                // Cek jika rotasi wajah di luar batas tertentu atau jika landmark wajah terlihat
                if (rotX.abs() < 30 &&
                    rotY.abs() < 30 &&
                    rotZ.abs() < 30 &&
                    leftEyeOpen >= 0.70 &&
                    rightEyeOpen >= 0.70 &&
                    smilingProb > 0.00) {
                  // Jika rotasi kepala tidak terlalu ekstrim dan landmark wajah valid
                  // Anggap ini sebagai wajah asli
                  await handleCheckOut(image!);

                  // Navigasi ke AbsenceSuccessPage setelah check-in berhasil
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AbsencePage()),
                  );

                  // Tampilkan Snackbar sukses
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Check-out berhasil!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (stableFrames >= maxStableFrames) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Row(
                      children: [
                        Icon(
                          Icons.face_retouching_natural_outlined,
                          color: Colors.white,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Pastikan wajah anda asli!",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      ],
                    ),
                    backgroundColor: Colors.redAccent,
                    shape: StadiumBorder(),
                    behavior: SnackBarBehavior.floating,
                  ));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Row(
                      children: [
                        Icon(
                          Icons.face_retouching_natural_outlined,
                          color: Colors.white,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Ups, pastikan wajah Anda terlihat jelas dengan cahaya yang cukup!",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      ],
                    ),
                    backgroundColor: Colors.redAccent,
                    shape: StadiumBorder(),
                    behavior: SnackBarBehavior.floating,
                  ));
                }
              }
            }
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.face_retouching_natural_outlined,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Tidak ada wajah yang terdeteksi. Pastikan wajah Anda terlihat jelas!",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.redAccent,
          shape: StadiumBorder(),
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }
}
