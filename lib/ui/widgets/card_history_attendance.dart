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
  final EmployeeModel employee; // 🔹 terima dari parent

  const CardHistoryAttendance({
    super.key,
    this.onTap,
    required this.absence,
    required this.employee,
  });

  @override
  State<CardHistoryAttendance> createState() => _CardHistoryAttendanceState();
}

class _CardHistoryAttendanceState extends State<CardHistoryAttendance> {
  DateTime? checkPointTime;

  @override
  void initState() {
    super.initState();
    loadCheckPointTime(); // 🔹 hanya fetch checkpoint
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
        return result.first;
      }
    } catch (e) {
      print('Error fetching checkpoint: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    String formatTime(DateTime? time) {
      if (time == null) return '-';
      return DateFormat('HH:mm').format(time);
    }

    String formatDate(DateTime? date) {
      if (date == null) return '-';
      return DateFormat('dd MMM yyyy').format(date);
    }

    // Badge warna sesuai status
    Color backgroundBadge;
    Color textBadgeColor;

    if (widget.absence.status?.toLowerCase() == 'present' ||
        widget.absence.status?.toLowerCase() == 'hadir' ||
        widget.absence.status?.toLowerCase() == 'presence') {
      backgroundBadge = lightSuccess;
      textBadgeColor = successColor;
    } else if (widget.absence.status?.toLowerCase() == 'leave' ||
        widget.absence.status?.toLowerCase() == 'cuti') {
      backgroundBadge = lightWarning;
      textBadgeColor = warningColor;
    } else {
      backgroundBadge = lightDanger;
      textBadgeColor = dangerColor;
    }

    TextStyle textColorCheckIn = widget.absence.statusCheckIn == "On Time"
        ? successTextStyle
        : dangerTextStyle;

    TextStyle textColorCheckOut = widget.absence.statusCheckOut == "On Time"
        ? successTextStyle
        : dangerTextStyle;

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
        ],
      ),
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // 🔹 Tanggal & Badge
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
                  widget.absence.status?.toLowerCase() == "present" ||
                          widget.absence.status?.toLowerCase() == "hadir" ||
                          widget.absence.status?.toLowerCase() == "presence"
                      ? "Present"
                      : widget.absence.status?.toLowerCase() == "revision"
                          ? "Revisi"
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
          const SizedBox(height: 12),

          // 🔹 Check In / Point / Out
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAttendanceItem(
                context,
                icon: 'assets/ic_clockin_widget.svg',
                title: 'Check In',
                time: formatTime(widget.absence.checkIn),
                style: textColorCheckIn,
                onTap: () {
                  if (widget.absence.checkIn == null ||
                      widget.absence.status == "Kosong") {
                    showCustomSnackbarDanger(context, 'Tidak ada data absensi');
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AttendanceHistoryDetailPage(
                            absence: widget.absence),
                      ),
                    );
                  }
                },
              ),
              _buildAttendanceItem(
                context,
                icon: 'assets/ic_check_point.svg',
                title: 'Check Point',
                time: formatTime(checkPointTime),
                style: successTextStyle,
                onTap: () {
                  if (widget.absence.checkIn == null ||
                      widget.absence.status == "Kosong") {
                    showCustomSnackbarDanger(context, 'Tidak ada data absensi');
                  } else {
                    final formattedDate = DateFormat('yyyy-MM-dd')
                        .format(widget.absence.absenceDate!);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CheckPointDetailPage(date: formattedDate),
                      ),
                    );
                  }
                },
              ),
              _buildAttendanceItem(
                context,
                icon: 'assets/ic_clockout_widget.svg',
                title: 'Check Out',
                time: formatTime(widget.absence.checkOut),
                style: textColorCheckOut,
                onTap: () {
                  if (widget.absence.checkIn == null ||
                      widget.absence.status == "Kosong") {
                    showCustomSnackbarDanger(context, 'Tidak ada data absensi');
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AttendanceHistoryDetailPage(
                            absence: widget.absence),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceItem(
    BuildContext context, {
    required String icon,
    required String title,
    required String time,
    required TextStyle style,
    VoidCallback? onTap,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(icon, width: 32),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: blackTextStyle.copyWith(
                    fontSize: 10,
                    fontWeight: semibold,
                  )),
              const SizedBox(height: 2),
              Text(time,
                  style: style.copyWith(
                    fontSize: 10,
                    fontWeight: semibold,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}
