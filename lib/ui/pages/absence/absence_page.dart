import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/absence/absence_bloc.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/check_point_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/employee_office.dart';
import 'package:tazk_force/models/office_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/services/office_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/absence/absence_checkout_success_page.dart';
import 'package:tazk_force/ui/pages/absence/absence_checkpoint_success_page.dart';
import 'package:tazk_force/ui/pages/absence/absence_success_page.dart';
import 'package:tazk_force/ui/pages/absence/camera_check_out_express_page.dart';
import 'package:tazk_force/ui/pages/absence/camera_check_out_page.dart';
import 'package:tazk_force/ui/pages/absence/camera_check_point_page.dart';
import 'package:tazk_force/ui/pages/absence/camera_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_today_attendance.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:maps_toolkit/maps_toolkit.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';

class AbsencePage extends StatefulWidget {
  final XFile? image;

  const AbsencePage({super.key, this.image});

  @override
  State<AbsencePage> createState() => _AbsencePageState(this.image);
}

class _AbsencePageState extends State<AbsencePage> {
  _AbsencePageState(this.image);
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
  List<EmployeeOffice>? employeeOffices;
  bool isOfficeLoading = false;

  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();

    loadEmployeeData().then((_) {
      updateDistanceAlert();
      checkTodayAttendance(); // Panggil setelah employee data dimuat
    });
    loadEmployeeOffice();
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

  Future<void> loadEmployeeOffice() async {
    setState(() {
      isOfficeLoading = true;
    });

    final data = await fetchEmployeeOffice();

    setState(() {
      employeeOffices = data;
      isOfficeLoading = false;
    });
  }

  // Future<void> checkTodayAttendance() async {
  //   if (employee == null) return;

  //   setState(() => isLoading = true);
  //   try {
  //     List<AbsenceModel> absences = await _absenceService.getAbsences();
  //     todayAbsence = absences.firstWhere(
  //       (absence) =>
  //           absence.employeeId == employee!.idEmployee &&
  //           absence.absenceDate != null &&
  //           absence.absenceDate!.year == now.year &&
  //           absence.absenceDate!.month == now.month &&
  //           absence.absenceDate!.day == now.day,
  //       orElse: () => AbsenceModel(),
  //     );

  //     isCheckedIn = todayAbsence != null && todayAbsence!.checkIn != null;
  //     isCheckedPoint = todayAbsence != null && todayAbsence!.checkPoint != null;
  //     isCheckedOut = todayAbsence != null && todayAbsence!.checkOut != null;

  //     // Cek apakah tanggal berubah, jika ya maka reset semua status
  //     DateTime nowDate = DateTime.now();
  //     if (todayAbsence != null &&
  //         todayAbsence!.absenceDate!.day != nowDate.day) {
  //       isCheckedIn = false;
  //       isCheckedPoint = false;
  //       isCheckedOut = false;
  //     }
  //   } catch (e) {
  //     print('Error loading today\'s absence status: $e');
  //   } finally {
  //     setState(() => isLoading = false);
  //   }
  // }
  Future<void> checkTodayAttendance() async {
    if (employee == null) return;

    setState(() => isLoading = true);
    try {
      final nowDate = DateTime.now();
      // final nowDate = DateTime(2025, 7, 9); // for debugging
      final formattedDate =
          "${nowDate.year}-${nowDate.month.toString().padLeft(2, '0')}-${nowDate.day.toString().padLeft(2, '0')}";

      // Cek absence (untuk checkIn dan checkOut)
      List<AbsenceModel> absences = await _absenceService.getAbsences();
      todayAbsence = absences.firstWhere(
        (absence) =>
            absence.employeeId == employee!.idEmployee &&
            absence.absenceDate != null &&
            absence.absenceDate!.year == nowDate.year &&
            absence.absenceDate!.month == nowDate.month &&
            absence.absenceDate!.day == nowDate.day,
        orElse: () => AbsenceModel(),
      );

      isCheckedIn = todayAbsence != null && todayAbsence!.checkIn != null;
      isCheckedOut = todayAbsence != null && todayAbsence!.checkOut != null;

      // Ambil data checkpoint dari service baru
      List<CheckPointModel> checkpoints =
          await _absenceService.getCheckPoints(formattedDate);

      // Cek apakah employee punya checkpoint di tanggal hari ini
      isCheckedPoint =
          checkpoints.any((cp) => cp.employeeId == employee!.idEmployee);

      // Jika tanggal berubah (harusnya tidak perlu karena kita selalu pakai now), tapi tetap dicek
      if (todayAbsence != null &&
          todayAbsence!.absenceDate!.day != nowDate.day) {
        isCheckedIn = false;
        isCheckedPoint = false;
        isCheckedOut = false;
      }
    } catch (e) {
      print('Error loading today\'s attendance and checkpoint: $e');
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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    Size size = MediaQuery.of(context).size;
    DateTime now = DateTime.now();
    String formattedDate = DateFormat('EEEE • dd MMM yyyy').format(now);
    String formattedTime = DateFormat('HH.mm').format(now);

    TextStyle currentTextColor;
    if (now.hour > 8 || (now.hour == 8 && now.minute > 0)) {
      currentTextColor = dangerTextStyle;
    } else {
      currentTextColor = successTextStyle;
    }
    bool isOutsideAllRadius() {
      if (employeeOffices == null || employeeOffices!.isEmpty) return true;

      // True jika JARAK > seluruh radius (berarti user di luar coverage semua kantor)
      return employeeOffices!
          .every((office) => distanceAlert > office.radius.toDouble());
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
                  Navigator.popAndPushNamed(context, '/home');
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
        body: ListView(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
          ),
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                    Text(
                      formattedDate,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: regular,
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
                      title: 'Jadwal',
                      titleColor: secondaryTextStyle,
                    ),
                    CustomText(
                      title: employee != null
                          ? '${employee!.shift}, ${employee!.formatTimeOfDay(employee!.timeStart!)} - ${employee!.formatTimeOfDay(employee!.timeEnd!)}'
                          : 'Employee not found',
                      titleColor: blackTextStyle,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BlocProvider(
                  create: (context) =>
                      AbsenceBloc(AbsenceService())..add(FetchAbsenceDetail()),
                  child: BlocBuilder<AbsenceBloc, AbsenceState>(
                    builder: (context, state) {
                      if (state is AbsenceLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is AbsenceDetailSuccess) {
                        // Fungsi untuk mengambil data berdasarkan typeAbsen
                        AbsenceData? getAbsenceByType(
                            List<AbsenceData> list, String type) {
                          try {
                            return list
                                .firstWhere((absen) => absen.typeAbsen == type);
                          } catch (_) {
                            return null;
                          }
                        }

                        final checkIn =
                            getAbsenceByType(state.detailAbsences, 'checkIn');
                        final checkOut =
                            getAbsenceByType(state.detailAbsences, 'checkOut');

                        // Fungsi format waktu
                        String formatTime(DateTime? dateTime) {
                          if (dateTime == null) return '-';
                          return DateFormat('HH.mm').format(dateTime);
                        }

                        // Menentukan warna teks berdasarkan statusAbsen
                        TextStyle textColorCheckIn = successTextStyle;
                        TextStyle textColorCheckOut = successTextStyle;

                        if (checkIn != null) {
                          textColorCheckIn = checkIn.statusAbsen == "On Time"
                              ? successTextStyle
                              : dangerTextStyle;
                        }

                        if (checkOut != null) {
                          textColorCheckOut = checkOut.statusAbsen == "On Time"
                              ? successTextStyle
                              : dangerTextStyle;
                        }

                        return CardTodayAbenceNew(
                          checkIn: formatTime(checkIn?.tanggalAbsen),
                          checkOut: formatTime(checkOut?.tanggalAbsen),
                          titleColorCheckIn: textColorCheckIn,
                          titleColorCheckOut: textColorCheckOut,
                        );
                      }

                      if (state is AbsenceDetailFailure) {
                        return Center(
                            child: Text('Gagal memuat data: ${state.error}'));
                      }

                      return const SizedBox(); // default state
                    },
                  ),
                ),

                const SizedBox(height: 12),

                BlocProvider<AbsenceBloc>(
                  create: (context) =>
                      AbsenceBloc(AbsenceService())..add(FetchAbsenceDetail()),
                  child: BlocBuilder<AbsenceBloc, AbsenceState>(
                    builder: (context, state) {
                      if (state is AbsenceLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is AbsenceDetailSuccess) {
                        final checkPoints = state.detailAbsences
                            .where((absen) => absen.typeAbsen == 'checkPoint')
                            .toList();

                        if (checkPoints.isEmpty) {
                          return const CheckPointEmpty();
                        }

                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: whiteColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 7,
                                offset: const Offset(3, 3),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 15,
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Check Point',
                                style: blackTextStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: semibold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 8),
                              Divider(color: lightSecondary),
                              const SizedBox(height: 12),
                              ...checkPoints.map((item) {
                                final waktu = DateFormat('HH:mm').format(
                                    item.tanggalAbsen ?? DateTime.now());
                                final photo = item.photo ?? '';

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/ic_check_point.svg',
                                                  width: 32,
                                                ),
                                                const SizedBox(width: 10),
                                                Text(
                                                  waktu,
                                                  style:
                                                      blackTextStyle.copyWith(
                                                    fontSize: 12,
                                                    fontWeight: semibold,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              item.description ?? '-',
                                              style: blackTextStyle.copyWith(
                                                fontSize: 12,
                                                fontWeight: medium,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          image: DecorationImage(
                                            image: photo.isNotEmpty
                                                ? (photo.startsWith('http')
                                                    ? NetworkImage(photo)
                                                    : NetworkImage(
                                                        '$baseUrlImage$photo'))
                                                : const AssetImage(
                                                        'assets/avatar.png')
                                                    as ImageProvider,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        );
                      } else if (state is AbsenceDetailFailure) {
                        return Center(
                            child: Text('Gagal memuat data: ${state.error}'));
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),

                // const SizedBox(height: 12),
                // isCheckedIn && isCheckedPoint
                //     ? const SizedBox()
                //     : isCheckedIn
                //         ? TextAreaField(
                //             label: 'Deskripsi',
                //             hintText: 'Deskripsi...',
                //             controller: _descriptionController,
                //           )
                //         : const SizedBox(),
                const SizedBox(height: 50),
                (isCheckedIn && isCheckedPoint)
                    ? (isOutsideAllRadius()
                        ? Text(
                            "Posisi Anda berada di luar coverage yang diijinkan",
                            style: dangerTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: semibold,
                            ),
                            textAlign: TextAlign.center,
                          )
                        : const SizedBox())
                    : (isCheckedIn
                        ? const SizedBox()
                        : (isOutsideAllRadius()
                            ? Text(
                                "Posisi Anda berada di luar coverage yang diijinkan",
                                style: dangerTextStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: semibold,
                                ),
                                textAlign: TextAlign.center,
                              )
                            : const SizedBox()))
              ],
            ),
          ],
        ),
        bottomNavigationBar: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(20.0),
                child: isCheckedOut
                    ? CustomFilledButton(
                        title: 'Back Home',
                        color: primaryColor,
                        onPressed: () {
                          Navigator.pushNamed(context, '/home');
                        },
                      )
                    : isCheckedIn && isCheckedPoint
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const CameraCheckPointPage(),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: whiteColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(100),
                                        side: BorderSide(
                                          color: primaryColor,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      "Check Point",
                                      style: primaryTextStyle.copyWith(
                                        fontSize: 16,
                                        fontWeight: semibold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CustomFilledButton(
                                  title: isCheckOutProgress
                                      ? 'Loading...'
                                      : 'Check Out',
                                  color:
                                      isOutsideAllRadius() || isCheckOutProgress
                                          ? secondaryColor
                                          : dangerColor,
                                  isLoading: isCheckInProgress,
                                  onPressed:
                                      isOutsideAllRadius() || isCheckOutProgress
                                          ? null
                                          : () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const CameraCheckOutPage(),
                                                ),
                                              );
                                            },
                                ),
                              ),
                            ],
                          )
                        : isCheckedIn && !isCheckedPoint
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                      child: CustomFilledButton(
                                    title: isCheckPointProgress
                                        ? 'Loading...'
                                        : 'Check Point',
                                    color: isCheckPointProgress
                                        ? secondaryColor
                                        : primaryColor,
                                    isLoading: isCheckInProgress,
                                    onPressed: isCheckPointProgress
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const CameraCheckPointPage(),
                                              ),
                                            );
                                          },
                                  )),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CustomFilledButton(
                                      title: 'Check Out',
                                      color: secondaryColor,
                                      onPressed: null,
                                    ),
                                  ),
                                ],
                              )
                            : !isCheckedIn && isCheckedPoint
                                // ✅ Checkout Express
                                ? Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Expanded(
                                        child: employee?.latitude == null ||
                                                employee?.longitude == null
                                            ? CustomFilledButton(
                                                title: 'Check In',
                                                color: secondaryColor,
                                                onPressed: null,
                                              )
                                            : CustomFilledButton(
                                                title: isCheckInProgress
                                                    ? 'Loading...'
                                                    : 'Check In',
                                                color: isOutsideAllRadius() ||
                                                        isCheckInProgress
                                                    ? secondaryColor
                                                    : primaryColor,
                                                isLoading: isCheckInProgress,
                                                onPressed:
                                                    isOutsideAllRadius() ||
                                                            isCheckInProgress
                                                        ? null
                                                        : () {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (context) =>
                                                                        const CameraAbsencePage(),
                                                              ),
                                                            );
                                                          },
                                              ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: SizedBox(
                                          width: double.infinity,
                                          height: 54,
                                          child: TextButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const CameraCheckPointPage(),
                                                ),
                                              );
                                            },
                                            style: TextButton.styleFrom(
                                              backgroundColor: whiteColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(100),
                                                side: BorderSide(
                                                  color: primaryColor,
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              "Check Point",
                                              style: primaryTextStyle.copyWith(
                                                fontSize: 16,
                                                fontWeight: semibold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: CustomFilledButton(
                                          title: isCheckOutProgress
                                              ? 'Loading...'
                                              : 'Check Out',
                                          color: isOutsideAllRadius() ||
                                                  isCheckOutProgress
                                              ? secondaryColor
                                              : dangerColor,
                                          isLoading: isCheckInProgress,
                                          onPressed: isOutsideAllRadius() ||
                                                  isCheckOutProgress
                                              ? null
                                              : () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          const CameraCheckOutExpressPage(),
                                                    ),
                                                  );
                                                },
                                        ),
                                      ),
                                    ],
                                  )
                                // ✅ Belum checkin dan belum checkpoint
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Expanded(
                                        child: employee?.latitude == null ||
                                                employee?.longitude == null
                                            ? CustomFilledButton(
                                                title: 'Check In',
                                                color: secondaryColor,
                                                onPressed: null,
                                              )
                                            : CustomFilledButton(
                                                title: isCheckInProgress
                                                    ? 'Loading...'
                                                    : 'Check In',
                                                color: isOutsideAllRadius() ||
                                                        isCheckInProgress
                                                    ? secondaryColor
                                                    : primaryColor,
                                                isLoading: isCheckInProgress,
                                                onPressed:
                                                    isOutsideAllRadius() ||
                                                            isCheckInProgress
                                                        ? null
                                                        : () {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (context) =>
                                                                        const CameraAbsencePage(),
                                                              ),
                                                            );
                                                          },
                                              ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: SizedBox(
                                          width: double.infinity,
                                          height: 54,
                                          child: TextButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const CameraCheckPointPage(),
                                                ),
                                              );
                                            },
                                            style: TextButton.styleFrom(
                                              backgroundColor: whiteColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(100),
                                                side: BorderSide(
                                                  color: primaryColor,
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              "Check Point",
                                              style: primaryTextStyle.copyWith(
                                                fontSize: 16,
                                                fontWeight: semibold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: CustomFilledButton(
                                          title: 'Check Out',
                                          color: secondaryColor,
                                          onPressed: null,
                                        ),
                                      ),
                                    ],
                                  ),
              ));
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
