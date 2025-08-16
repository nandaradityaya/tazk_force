import 'dart:io';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:lottie/lottie.dart';
import 'package:tazk_force/shared/facedetection/google_ml_kit.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/pages/absence/check_point_page.dart';

class CameraCheckPointPage extends StatefulWidget {
  const CameraCheckPointPage({super.key});

  @override
  State<CameraCheckPointPage> createState() => _State();
}

class _State extends State<CameraCheckPointPage> with TickerProviderStateMixin {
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
  int selectedCameraIndex = 1; // default ke depan (front), biasanya index 1

  @override
  void initState() {
    super.initState();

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

  Future<void> loadCamera() async {
    cameras = await availableCameras();

    if (cameras == null || cameras!.isEmpty) {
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
      return;
    }

    // Tutup controller lama sebelum ganti
    if (controller != null) {
      await controller!.dispose();
    }

    controller = CameraController(
      cameras![selectedCameraIndex],
      ResolutionPreset.max,
      enableAudio: false,
    );

    await controller!.initialize();

    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildCameraPreview() {
    final isFrontCamera =
        controller!.description.lensDirection == CameraLensDirection.front;

    final cameraPreview = CameraPreview(controller!);

    return isFrontCamera
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..rotateY(math.pi),
            child: cameraPreview,
          )
        : cameraPreview;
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
                    child: Text(
                      "Ups, kamera bermasalah!",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : !controller!.value.isInitialized
                    ? const Center(child: CircularProgressIndicator())
                    : _buildCameraPreview(),
          ),

          // ANIMASI LOTTIE
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Lottie.asset(
              "assets/face_id_ring.json",
              fit: BoxFit.cover,
            ),
          ),

          // TOMBOL SWITCH KAMERA
          Positioned(
            bottom: 250,
            right: 20,
            child: ClipOval(
              child: Material(
                color: Colors.black45,
                child: InkWell(
                  splashColor: Colors.white24,
                  onTap: () async {
                    if (cameras == null || cameras!.isEmpty) return;

                    setState(() {
                      selectedCameraIndex = selectedCameraIndex == 0 ? 1 : 0;
                    });

                    await loadCamera(); // reload kamera dengan index baru
                  },
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.cameraswitch, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),

          // BAGIAN BAWAH (INSTRUKSI + TOMBOL AMBIL GAMBAR)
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
                  const SizedBox(height: 20),
                  Text(
                    "Pindai wajah Anda untuk kehadiran.",
                    style: blackTextStyle.copyWith(fontSize: 16),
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
                                                CheckPointPage(image: image),
                                          ),
                                        );
                                });
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.error_outline,
                                          color: Colors.white),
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
                                ),
                              );
                            }
                          },
                          child: const SizedBox(
                            width: 60,
                            height: 60,
                            child: Icon(Icons.camera_enhance_outlined,
                                color: Colors.white),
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

  double previousLeftEyeOpen = 0.0;
  double previousRightEyeOpen = 0.0;
  late int stableFrames = 0;
  int maxStableFrames = 10;

  //face detection
  Future<void> processImage(InputImage inputImage) async {
    if (isBusy) return;
    isBusy = true;

    // Simulasi proses (jika perlu delay)
    await Future.delayed(const Duration(milliseconds: 500));
    isBusy = false;

    if (mounted) {
      setState(() {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => CheckPointPage(image: image),
          ),
        );
      });
    }
  }
}
