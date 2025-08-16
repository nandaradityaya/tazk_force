import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/office_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/services/office_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/absence/absence_checkout_success_page.dart';
import 'package:tazk_force/ui/pages/absence/absence_checkpoint_success_page.dart';
import 'package:tazk_force/ui/pages/absence/absence_page.dart';
import 'package:tazk_force/ui/pages/absence/absence_success_page.dart';
import 'package:tazk_force/ui/pages/absence/camera_check_point_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:maps_toolkit/maps_toolkit.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';

class CheckPointPage extends StatefulWidget {
  final XFile? image;

  const CheckPointPage({super.key, this.image});

  @override
  State<CheckPointPage> createState() => _CheckPointPageState(this.image);
}

class _CheckPointPageState extends State<CheckPointPage> {
  _CheckPointPageState(this.image);
  EmployeeModel? employee;
  final AbsenceService _absenceService = AbsenceService();
  AbsenceModel? todayAbsence;
  bool isCheckedIn = false;
  bool isCheckedPoint = false;
  bool isCheckedOut = false;
  XFile? image;
  String strAlamat = "";
  bool isLoading = false;
  double dLat = 0.0, dLong = 0.0;
  final DateTime now = DateTime.now();
  final controllerName = TextEditingController();
  double distanceAlert = 0.0; // Variabel global untuk distanceAlert
  bool isCheckInProgress = false;
  bool isCheckPointProgress = false;
  bool isCheckOutProgress = false;
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();

    loadEmployeeData().then((_) {
      updateDistanceAlert();
      checkTodayAttendance(); // Panggil setelah employee data dimuat
    });
// Periksa status lokasi dan izin
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();

      if (!isLocationEnabled ||
          permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Tampilkan dialog pengungkapan hanya jika lokasi belum diizinkan
        bool isAccepted = await showLocationDisclosureDialog(context);
        if (isAccepted) {
          // Jika pengguna menyetujui, lanjutkan meminta izin lokasi
          bool hasPermission = await handleLocationPermission();
          if (hasPermission) {
            if (image != null) {
              setState(() {
                isLoading = true;
              });
              getGeoLocationPosition();
            }
          } else {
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
      } else {
        // Lanjutkan tanpa dialog jika lokasi sudah diizinkan
        if (image != null) {
          setState(() {
            isLoading = true;
          });
          getGeoLocationPosition();
        }
      }
    });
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
      // print('Error loading today\'s absence status: $e');
    } finally {
      setState(() => isLoading = false);
    }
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

    await getAddressFromLongLat(position); // Tetapkan alamat jika lokasi valid
    return true;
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

  Future<void> handleCheckIn() async {
    if (isCheckInProgress) return; // Cegah jika masih loading
    setState(() {
      isCheckInProgress = true;
    });

    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mohon foto terlebih dahulu"),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        isCheckInProgress = false;
      });
      return;
    }

    bool isLocationValid = await getGeoLocationPosition();
    if (!isLocationValid) {
      setState(() {
        isCheckInProgress = false;
      });
      return;
    }

    showLoaderDialog(context);
    final compressedPhoto = await compressImageTo1MB(image!);

    try {
      await _absenceService.checkIn(
        employeeId: employee!.idEmployee!,
        absenceDate: DateTime.now(),
        checkIn: DateTime.now(),
        latitude: dLat,
        longitude: dLong,
        officeId: 1,
        photoIn: XFile(compressedPhoto.path),
        status: "Present",
      );
      Navigator.pop(context);
      setState(() {
        isCheckedIn = true;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AbsencePage()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: const Text("Check-in berhasil"),
            backgroundColor: successColor),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Gagal check-in: $e"), backgroundColor: dangerColor),
      );
    } finally {
      setState(() {
        isCheckInProgress = false;
      });
    }
  }

  Future<void> handleCheckPoint() async {
    if (isCheckPointProgress) return; // Cegah jika masih loading
    setState(() {
      isCheckPointProgress = true;
    });

    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mohon foto terlebih dahulu"),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        isCheckPointProgress = false;
      });
      return;
    }

    if (_descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mohon lengkapi semua data"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validasi lokasi
    bool isLocationValid = await getGeoLocationPosition();
    if (!isLocationValid) {
      setState(() {
        isCheckPointProgress = false;
      });
      return;
    }

    showLoaderDialog(context);
    final compressedPhotoCheck = await compressImageTo1MB(image!);

    try {
      await _absenceService.checkPoint(
        idAbsence: 1,
        employeeId: employee!.idEmployee!,
        checkPoint: DateTime.now(),
        latitude: dLat,
        longitude: dLong,
        photoCheck: XFile(compressedPhotoCheck.path),
        description: _descriptionController.text,
      );

      Navigator.pop(context);
      setState(() {
        isCheckedPoint = true;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AbsencePage()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: const Text("Check-point berhasil"),
            backgroundColor: successColor),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Gagal check-point: $e"),
            backgroundColor: dangerColor),
      );
    } finally {
      setState(() {
        isCheckPointProgress = false;
      });
    }
  }

  Future<void> handleCheckOut() async {
    if (isCheckOutProgress) return; // Cegah penekanan ganda
    setState(() {
      isCheckOutProgress = true;
    });

    if (todayAbsence == null ||
        todayAbsence!.idAbsence == null ||
        todayAbsence!.employeeId != employee!.idEmployee) {
      return;
    }

    await getGeoLocationPosition();

    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mohon foto terlebih dahulu."),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        isCheckOutProgress = false;
      });
      return;
    }

    // Validasi lokasi
    bool isLocationValid = await getGeoLocationPosition();
    if (!isLocationValid) {
      return;
    }

    showLoaderDialog(context);
    final compressedPhotoOut = await compressImageTo1MB(image!);

    try {
      await _absenceService.checkOut(
        idAbsence: todayAbsence!.idAbsence!,
        employeeId: employee!.idEmployee!,
        checkOut: DateTime.now(),
        latitude: dLat,
        longitude: dLong,
        photoOut: XFile(compressedPhotoOut.path),
      );

      Navigator.pop(context);
      setState(() {
        isCheckedOut = true; // Set status check-out ke true
        // Reset semua status untuk memungkinkan absensi kembali
        isCheckedIn = false;
        isCheckedPoint = false;
        isCheckedOut = false;
        isCheckOutProgress = false;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => const AbsenceCheckoutSuccessPage()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: const Text("Check-out berhasil."),
            backgroundColor: successColor),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Gagal check-out: $e"), backgroundColor: dangerColor),
      );
      setState(() {
        isCheckOutProgress = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    Size size = MediaQuery.of(context).size;
    DateTime now = DateTime.now();
    String formattedTime = DateFormat('HH.mm').format(now);

    TextStyle currentTextColor;
    if (now.hour > 8 || (now.hour == 8 && now.minute > 0)) {
      currentTextColor = dangerTextStyle;
    } else {
      currentTextColor = successTextStyle;
    }

    return Scaffold(
      backgroundColor: lightBackgroundColor,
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
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus(); // Menutup keyboard
        },
        behavior:
            HitTestBehavior.opaque, // Penting agar area kosong bisa disentuh
        child: ListView(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 30,
          ),
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const CameraCheckPointPage()));
                  },
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                    width: size.width,
                    height: 204,
                    child: DottedBorder(
                      radius: const Radius.circular(10),
                      borderType: BorderType.RRect,
                      color: primaryColor,
                      strokeWidth: 1,
                      dashPattern: const [5, 5],
                      child: SizedBox.expand(
                        child: FittedBox(
                          child: image != null
                              ? Image.file(File(image!.path), fit: BoxFit.cover)
                              : Icon(
                                  Icons.camera_enhance_outlined,
                                  color: primaryColor,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      employee != null
                          ? '${employee!.firstname} ${employee!.lastname}'
                          : 'Mohon tunggu...',
                      style: blackTextStyle.copyWith(
                        fontSize: 18,
                        fontWeight: semibold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Kantor',
                      titleColor: secondaryTextStyle,
                    ),
                    isLoading
                        ? CustomText(
                            title: 'Mohon Tunggu...',
                            titleColor: blackTextStyle,
                          )
                        : FutureBuilder<OfficeModel>(
                            future: employee!.officeId != null
                                ? OfficeService()
                                    .fetchOfficeById(employee!.officeId!)
                                : Future.error('Office ID is null'),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return CustomText(
                                  title: 'Mohon Tunggu...',
                                  titleColor: blackTextStyle,
                                );
                              }
                              if (snapshot.hasError) {
                                return Center(
                                    child: Text(
                                        'Terjadi kesalahan: ${snapshot.error}'));
                              }
                              if (snapshot.hasData) {
                                final office = snapshot.data!;
                                return CustomText(
                                  title: employee != null
                                      ? '${office.name}'
                                      // Use empty string if lastname is null
                                      : 'Employee not found',
                                  titleColor: blackTextStyle,
                                );
                              } else {
                                return CustomText(
                                  title: 'Employee not found',
                                  titleColor: blackTextStyle,
                                );
                              }
                            },
                          ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Waktu',
                      titleColor: secondaryTextStyle,
                    ),
                    CustomText(
                      title: formattedTime,
                      titleColor: currentTextColor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextAreaField(
                  label: 'Deskripsi',
                  hintText: 'Deskripsi...',
                  controller: _descriptionController,
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: CustomFilledButton(
                title: isCheckPointProgress ? "Loading..." : 'Check Point',
                color: isCheckPointProgress ? secondaryColor : primaryColor,
                isLoading: isCheckInProgress,
                onPressed: isCheckPointProgress ? null : handleCheckPoint,
              )),
    );
  }

  double _calculateDistance(LatLng start, LatLng end) {
    // Implement SphericalUtil.computeDistanceBetween or use another library for distance calculation
    return Geolocator.distanceBetween(
        start.latitude, start.longitude, end.latitude, end.longitude);
  }

  Future<File> compressImage(XFile imageFile) async {
    final result = await FlutterImageCompress.compressWithFile(
      imageFile.path,
      minWidth: 800,
      minHeight: 600,
      quality: 50,
    );
    final compressedFile = File('${imageFile.path}_compressed.jpg')
      ..writeAsBytesSync(result!);
    return compressedFile;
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
            Text("Layanan lokasi non-aktif. Silakan aktifkan layanan lokasi."),
          ],
        ),
        backgroundColor: Colors.redAccent,
        shape: StadiumBorder(),
        behavior: SnackBarBehavior.floating,
      ));
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.location_off,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Text("Izin lokasi ditolak."),
            ],
          ),
          backgroundColor: Colors.redAccent,
          shape: StadiumBorder(),
          behavior: SnackBarBehavior.floating,
        ));
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.location_off,
              color: Colors.white,
            ),
            SizedBox(width: 10),
            Text("Izin lokasi ditolak, kami tidak dapat mengakses."),
          ],
        ),
        backgroundColor: Colors.redAccent,
        shape: StadiumBorder(),
        behavior: SnackBarBehavior.floating,
      ));
      return false;
    }
    return true;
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
}
