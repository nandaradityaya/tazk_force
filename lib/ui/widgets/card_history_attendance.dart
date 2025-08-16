import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/check_point_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/ui/pages/attendance_history/attendance_history_detail_page.dart';
import 'package:tazk_force/ui/pages/attendance_history/check_point_detail_page.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardHistoryAttendance extends StatefulWidget {
  final VoidCallback? onTap;
  final AbsenceModel absence;

  const CardHistoryAttendance({
    super.key,
    this.onTap,
    required this.absence,
  });

  @override
  State<CardHistoryAttendance> createState() => _CardHistoryAttendanceState();
}

class _CardHistoryAttendanceState extends State<CardHistoryAttendance> {
  EmployeeModel? employee;
  bool isLoading = true;
  DateTime? checkPointTime;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    loadCheckPointTime();
  }

  Future<void> loadCheckPointTime() async {
    if (widget.absence.absenceDate == null) return;

    final formattedDate =
        DateFormat('yyyy-MM-dd').format(widget.absence.absenceDate!);
    final checkPoint = await fetchCheckPointByDate(formattedDate);

    if (checkPoint != null && mounted) {
      setState(() {
        checkPointTime = DateTime.tryParse(checkPoint.checkPoint);
      });
    }
  }

  Future<CheckPointModel?> fetchCheckPointByDate(String date) async {
    try {
      final result = await AbsenceService().getCheckPoints(date);
      if (result.isNotEmpty) {
        return result
            .first; // Ambil checkpoint pertama, diasumsikan hanya satu per tanggal
      }
    } catch (e) {
      print('Error fetching checkpoint: $e');
    }
    return null;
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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    String formatTime(DateTime? time) {
      if (time == null) return '-'; // Tampilkan tanda "-" jika waktu null
      return DateFormat('HH:mm').format(time);
    }

    String formatDate(DateTime? date) {
      if (date == null) return '-'; // Tampilkan tanda "-" jika tanggal null
      return DateFormat('dd MMM yyyy').format(date);
    }

    // Set background and text color based on leave status
    Color backgroundBadge;
    Color textBadgeColor;

    if (widget.absence.status?.toLowerCase() == 'present' ||
        widget.absence.status?.toLowerCase() == 'hadir' ||
        widget.absence.status?.toLowerCase() == 'presence') {
      backgroundBadge =
          lightSuccess; // Assuming lightSuccess is defined in your theme
      textBadgeColor = successColor;
    } else if (widget.absence.status?.toLowerCase() == 'leave' ||
        widget.absence.status?.toLowerCase() == 'cuti') {
      backgroundBadge =
          lightWarning; // Assuming lightWarning is defined in your theme
      textBadgeColor = warningColor;
    } else {
      backgroundBadge =
          lightDanger; // Default color if status doesn't match any condition
      textBadgeColor = dangerColor;
    }

    TextStyle textColorCheckIn = successTextStyle;
    TextStyle textColorCheckOut = successTextStyle;

    if (widget.absence.statusCheckIn != null) {
      textColorCheckIn = widget.absence.statusCheckIn == "On Time"
          ? successTextStyle
          : dangerTextStyle;
    }

    if (widget.absence.statusCheckOut != null) {
      textColorCheckOut = widget.absence.statusCheckOut == "On Time"
          ? successTextStyle
          : dangerTextStyle;
    }

    return Container(
      decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 7,
              offset: const Offset(3, 3),
            ),
          ]),
      padding: const EdgeInsets.only(
        top: 16,
        bottom: 16,
        left: 16,
        right: 16,
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDate(widget.absence.absenceDate),
                style: blackTextStyle.copyWith(
                  fontSize: 12,
                  fontWeight: semibold,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: backgroundBadge,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  widget.absence.status!.toLowerCase() == "Present" ||
                          widget.absence.status!.toLowerCase() == "hadir" ||
                          widget.absence.status!.toLowerCase() == "presence"
                      ? "Present"
                      : widget.absence.status!.toLowerCase() == "revision"
                          ? 'Revisi'
                          : widget.absence.status.toString(),
                  style: TextStyle(
                    color: textBadgeColor,
                    fontSize: 10,
                    fontWeight: semibold,
                  ),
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
              GestureDetector(
                onTap: () {
                  // Periksa apakah data absensi kosong atau belum ada check-in
                  if (widget.absence.checkIn == null ||
                      widget.absence.status == "Kosong") {
                    // Tampilkan snackbar jika tidak ada absensi
                    showCustomSnackbarDanger(context, 'Tidak ada data absensi');
                  } else {
                    // Navigasi ke halaman detail jika absensi ada
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AttendanceHistoryDetailPage(
                            absence: widget.absence),
                      ),
                    );
                  }
                },
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/ic_clockin_widget.svg',
                      width: 32,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check In',
                          style: blackTextStyle.copyWith(
                            fontSize: 10,
                            fontWeight: semibold,
                          ),
                        ),
                        const SizedBox(
                          height: 2,
                        ),
                        Text(
                          formatTime(widget.absence.checkIn),
                          style: textColorCheckIn.copyWith(
                              fontSize: 10, fontWeight: semibold),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (widget.absence.checkIn == null ||
                      widget.absence.status == "Kosong") {
                    showCustomSnackbarDanger(context, 'Tidak ada data absensi');
                  } else {
                    final formattedDate = DateFormat('yyyy-MM-dd')
                        .format(widget.absence.absenceDate!);

                    // print('formattedDate');
                    // print(formattedDate);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CheckPointDetailPage(date: formattedDate),
                      ),
                    );
                  }
                },
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/ic_check_point.svg',
                      width: 32,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check Point',
                          style: blackTextStyle.copyWith(
                            fontSize: 10,
                            fontWeight: semibold,
                          ),
                        ),
                        const SizedBox(
                          height: 2,
                        ),
                        Text(
                          formatTime(checkPointTime),
                          style: successTextStyle.copyWith(
                            fontSize: 10,
                            fontWeight: semibold,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Periksa apakah data absensi kosong atau belum ada check-in
                  if (widget.absence.checkIn == null ||
                      widget.absence.status == "Kosong") {
                    // Tampilkan snackbar jika tidak ada absensi
                    showCustomSnackbarDanger(context, 'Tidak ada data absensi');
                  } else {
                    // Navigasi ke halaman detail jika absensi ada
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AttendanceHistoryDetailPage(
                            absence: widget.absence),
                      ),
                    );
                  }
                },
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/ic_clockout_widget.svg',
                      width: 32,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check Out',
                          style: blackTextStyle.copyWith(
                            fontSize: 10,
                            fontWeight: semibold,
                          ),
                        ),
                        const SizedBox(
                          height: 2,
                        ),
                        Text(
                          formatTime(widget.absence.checkOut),
                          style: textColorCheckOut.copyWith(
                              fontSize: 10, fontWeight: semibold),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
