import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/approval_level/approval_level_bloc.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/approval_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/absence/revision_absence_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_approval_level.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AttendanceHistoryDetailPage extends StatefulWidget {
  final AbsenceModel absence;

  const AttendanceHistoryDetailPage({super.key, required this.absence});

  @override
  _AttendanceHistoryDetailPageState createState() =>
      _AttendanceHistoryDetailPageState();
}

class _AttendanceHistoryDetailPageState
    extends State<AttendanceHistoryDetailPage> {
  EmployeeModel? employee;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  // Helper function to format date
  String formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy').format(date);
  }

  // Helper function to format time
  String formatTime(DateTime? time) {
    if (time == null) return '';
    return DateFormat('HH.mm').format(time);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final primaryColor = getPrimaryColor(themeProvider.isDarkMode);
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Detail Kehadiran',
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
          backgroundColor: primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator()) // Tampilkan loading indicator saat memuat data
          : detail(context), // Tampilkan detail setelah data dimuat
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: TextButton(
                  onPressed: () {
                    // Navigasi ke halaman revisi
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RevisionAbsencePage(
                          idAbsence: widget.absence
                              .idAbsence, // Pass idAbsence ke halaman revisi
                        ),
                      ),
                    ).then((value) {
                      if (value == true) {
                        // Refresh halaman atau lakukan tindakan setelah revisi berhasil
                        setState(() {
                          // Refresh data absen jika perlu
                        });
                      }
                    });
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: whiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                      side: BorderSide(
                        color: primaryColor, // Warna border
                        width: 2, // Ketebalan border
                      ),
                    ),
                  ),
                  child: Text(
                    "Revisi",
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
                title: 'Kembali',
                color: secondaryColor,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget detail(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);
    // print("Photo URL: ${widget.absence.photoIn}");
    // print(
    //     "Final photo URL: ${widget.absence.photoIn!.startsWith('http') ? widget.absence.photoIn! : baseUrl + widget.absence.photoIn!}");

    // Set background and text color based on leave status
    Color backgroundBadge;
    Color textBadgeColor;

    if (widget.absence.status?.toLowerCase() == 'present') {
      backgroundBadge =
          lightSuccess; // Assuming lightSuccess is defined in your theme
      textBadgeColor = successColor;
    } else if (widget.absence.status?.toLowerCase() == 'leave') {
      backgroundBadge =
          lightWarning; // Assuming lightWarning is defined in your theme
      textBadgeColor = warningColor;
    } else {
      backgroundBadge =
          lightDanger; // Default color if status is neither approved nor pending
      textBadgeColor = dangerColor;
    }

    return ListView(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 40,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 175,
                          height: 175,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: widget.absence.photoIn != null &&
                                      widget.absence.photoIn!.isNotEmpty
                                  ? NetworkImage(widget.absence.photoIn!
                                          .startsWith('http')
                                      ? widget.absence
                                          .photoIn! // Use as-is if complete URL
                                      : baseUrlImage +
                                          widget.absence
                                              .photoIn!) // Prepend base URL if needed
                                  : const AssetImage('assets/avatar.png')
                                      as ImageProvider, // Fallback image
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        Text(
                          'Check In',
                          style: secondaryTextStyle.copyWith(
                            fontSize: 16,
                            fontWeight: semibold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Container(
                          width: 175,
                          height: 175,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: widget.absence.photoOut != null &&
                                      widget.absence.photoOut!.isNotEmpty
                                  ? NetworkImage(widget.absence.photoOut!
                                          .startsWith('http')
                                      ? widget.absence
                                          .photoOut! // Use as-is if complete URL
                                      : baseUrlImage +
                                          widget.absence
                                              .photoOut!) // Prepend base URL if needed
                                  : const AssetImage('assets/avatar.png')
                                      as ImageProvider, // Fallback image
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        Text(
                          'Check Out',
                          style: secondaryTextStyle.copyWith(
                            fontSize: 16,
                            fontWeight: semibold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(
                  height: 25,
                ),
                Text(
                  employee != null
                      ? '${employee!.firstname} ${employee!.lastname}' // Tampilkan nama jika employee tersedia
                      : 'Employee not found', // Tampilkan jika data tidak ada
                  style: blackTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(
                  height: 7,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: backgroundBadge,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    widget.absence.status ?? 'Unknown',
                    style: TextStyle(
                      color: textBadgeColor,
                      fontSize: 10,
                      fontWeight: semibold,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 40,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Tanggal',
                      titleColor: secondaryTextStyle,
                    ),
                    CustomText(
                      title: formatDate(widget.absence.absenceDate),
                      titleColor: blackTextStyle,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Waktu Check In',
                      titleColor: secondaryTextStyle,
                    ),
                    CustomText(
                      title: formatTime(widget.absence.checkIn),
                      titleColor: successTextStyle,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12,
                ),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     CustomText(
                //       title: 'Waktu Check Point',
                //       titleColor: secondaryTextStyle,
                //     ),
                //     CustomText(
                //       title: formatTime(widget.absence.checkPoint),
                //       titleColor: successTextStyle,
                //     ),
                //   ],
                // ),
                // const SizedBox(
                //   height: 12,
                // ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Waktu Check Out',
                      titleColor: secondaryTextStyle,
                    ),
                    CustomText(
                      title: formatTime(widget.absence.checkOut),
                      titleColor: successTextStyle,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Lokasi Check In',
                      titleColor: secondaryTextStyle,
                    ),
                    SizedBox(
                      height: 24,
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_pin,
                            size: 20,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 4),
                          // Button for viewing attachment
                          TextButton(
                            onPressed: () {
                              _viewLocation(widget.absence.latitudeIn,
                                  widget.absence.latitudeIn);
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              'Lihat',
                              style: primaryTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title: 'Lokasi Check Out',
                      titleColor: secondaryTextStyle,
                    ),
                    SizedBox(
                      height: 24,
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_pin,
                            size: 20,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 4),
                          // Button for viewing attachment
                          TextButton(
                            onPressed: () {
                              _viewLocation(widget.absence.latitudeOut,
                                  widget.absence.latitudeOut);
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              'Lihat',
                              style: primaryTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                BlocProvider(
                  create: (context) => ApprovalLevelBloc(ApprovalService())
                    ..add(FetchApprovalLevel(
                        'attendances', widget.absence.idAbsence!)),
                  child: BlocBuilder<ApprovalLevelBloc, ApprovalLevelState>(
                    builder: (context, state) {
                      if (state is ApprovalLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is ApprovalSuccess) {
                        return Column(
                          children: [
                            state.approvals.isNotEmpty
                                ? CustomText(
                                    title: 'Approval Status',
                                    titleColor: blackTextStyle,
                                  )
                                : const SizedBox(),
                            const SizedBox(height: 16),
                            ...state.approvals.map((approvalLevel) {
                              return CardApprovalLevel(
                                fullname: approvalLevel.fullname!,
                                isApprove: approvalLevel.isApprove == "approve"
                                    ? "Approve"
                                    : "Pending",
                                isApproveOn: approvalLevel.isApproveOn != null
                                    ? DateFormat('HH.mm, dd MMM yyyy')
                                        .format(approvalLevel.isApproveOn!)
                                    : 'Tanggal belum disetujui',
                                isApproveNote:
                                    approvalLevel.isApproveNote ?? '-',
                                textColor: approvalLevel.isApprove == "approve"
                                    ? successColor
                                    : warningColor,
                              );
                            }).toList(),
                          ],
                        );
                      } else if (state is ApprovalFailure) {
                        return Center(
                            child: Text(
                                "Gagal memuat data approval level: ${state.error}"));
                      }
                      return const SizedBox();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _viewLocation(String? latitude, String? longitude) {
    if (latitude != null || longitude != null) {
      showDialog<void>(
        context: context,
        barrierDismissible: true, // Klik di luar dialog untuk menutup
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(defaultMargin),
              decoration: BoxDecoration(
                color: lightBackgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              width: double.infinity,
              height: 400, // Atur tinggi dialog agar peta dapat terlihat
              child: Column(
                children: <Widget>[
                  // Text(
                  //   latitude ?? '',
                  //   style: blackTextStyle.copyWith(
                  //     fontSize: 14,
                  //     fontWeight: semibold,
                  //   ),
                  // ),
                  // Text(
                  //   longitude ?? '',
                  //   style: blackTextStyle.copyWith(
                  //     fontSize: 14,
                  //     fontWeight: semibold,
                  //   ),
                  // ),
                  Expanded(
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(
                          double.parse(latitude ?? '0.0'),
                          double.parse(longitude ?? '0.0'),
                        ),
                        zoom: 15.0, // Zoom level, atur sesuai kebutuhan
                      ),
                      markers: {
                        Marker(
                          markerId: MarkerId('marker_1'),
                          position: LatLng(
                            double.parse(latitude ?? '0.0'),
                            double.parse(longitude ?? '0.0'),
                          ),
                          infoWindow: InfoWindow(
                            title: 'Lokasi Anda',
                          ),
                        ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      showCustomSnackbarDangerBottom(
          context, 'Tidak ada lokasi'); // No attachment text
    }
  }
}
