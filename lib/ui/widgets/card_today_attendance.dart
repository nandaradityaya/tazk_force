import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/check_point_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/ui/pages/attendance_history/attendance_history_detail_page.dart';
import 'package:tazk_force/ui/pages/attendance_history/check_point_detail_page.dart';
import 'package:tazk_force/ui/widgets/skeleton.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardTodayAttendance extends StatefulWidget {
  final VoidCallback? onTap;
  final AbsenceModel absence;

  const CardTodayAttendance({
    super.key,
    this.onTap,
    required this.absence,
  });

  @override
  State<CardTodayAttendance> createState() => _CardTodayAttendanceState();
}

class _CardTodayAttendanceState extends State<CardTodayAttendance> {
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
    String formatDate(DateTime? date) {
      if (date == null) return ''; // Handle null date
      return DateFormat('dd MMM yyyy').format(date);
    }

    String formatTime(DateTime? time) {
      if (time == null) return ''; // Handle null case
      return DateFormat('HH.mm').format(time);
    }

    String? formatCheckInTime(DateTime? checkIn) {
      if (checkIn == null) return '-';
      return formatTime(checkIn);
    }

    String? formatCheckOutTime(DateTime? checkOut) {
      if (checkOut == null) return '-';
      return formatTime(checkOut);
    }

    String? formatCheckPointTime(DateTime? checkPoint) {
      if (checkPoint == null) return '-';
      return formatTime(checkPoint);
    }

    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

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
        padding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 15,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // Navigasi ke halaman detail dengan data AbsenceModel
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AttendanceHistoryDetailPage(absence: widget.absence),
                    ),
                  );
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
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(
                          height: 2,
                        ),
                        Text(
                          formatCheckInTime(widget.absence.checkIn) ?? '',
                          style: textColorCheckIn.copyWith(
                              fontSize: 10, fontWeight: semibold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(
              width: 6,
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CheckPointDetailPage(
                          date: widget.absence.absenceDate.toString()),
                    ),
                  );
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check Point',
                            style: blackTextStyle.copyWith(
                              fontSize: 10,
                              fontWeight: semibold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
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
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(
              width: 6,
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // Navigasi ke halaman detail dengan data AbsenceModel
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AttendanceHistoryDetailPage(absence: widget.absence),
                    ),
                  );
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check Out',
                            style: blackTextStyle.copyWith(
                              fontSize: 10,
                              fontWeight: semibold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(
                            height: 2,
                          ),
                          Text(
                            formatCheckOutTime(widget.absence.checkOut) ?? '',
                            style: textColorCheckOut.copyWith(
                              fontSize: 10,
                              fontWeight: semibold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ));
  }
}

class CardTodayAbenceNew extends StatelessWidget {
  final String? checkIn;
  final String? checkOut;
  final TextStyle? titleColorCheckIn;
  final TextStyle? titleColorCheckOut;

  const CardTodayAbenceNew({
    super.key,
    this.checkIn,
    this.checkOut,
    this.titleColorCheckIn,
    this.titleColorCheckOut,
  });

  @override
  Widget build(BuildContext context) {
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
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 30,
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/ic_clockin_widget.svg',
                  width: 35,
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
                        fontSize: 14,
                        fontWeight: semibold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      checkIn ?? '',
                      style: titleColorCheckIn?.copyWith(
                          fontSize: 14, fontWeight: semibold),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(
            width: 6,
          ),
          Expanded(
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/ic_clockout_widget.svg',
                  width: 35,
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Check Out',
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(
                        height: 2,
                      ),
                      Text(
                        checkOut ?? '',
                        style: titleColorCheckOut?.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatusAttendanceEmptyAbsence extends StatelessWidget {
  const StatusAttendanceEmptyAbsence({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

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
        top: 20,
        bottom: 20,
        left: 30,
        right: 30,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/ic_clockin_widget.svg',
                width: 35,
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
                      fontSize: 14,
                      fontWeight: semibold,
                    ),
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Text(
                    '-',
                    style: dangerTextStyle.copyWith(
                        fontSize: 14, fontWeight: semibold),
                  ),
                ],
              )
            ],
          ),
          Row(
            children: [
              SvgPicture.asset(
                'assets/ic_clockout_widget.svg',
                width: 35,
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
                      fontSize: 14,
                      fontWeight: semibold,
                    ),
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Text(
                    '-',
                    style: dangerTextStyle.copyWith(
                        fontSize: 14, fontWeight: semibold),
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}

class CheckPointEmpty extends StatelessWidget {
  const CheckPointEmpty({super.key});

  @override
  Widget build(BuildContext context) {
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
          ]),
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 15,
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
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
          const SizedBox(
            height: 8,
          ),
          Divider(
            color: lightSecondary,
          ),
          const SizedBox(
            height: 12,
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/ic_check_point.svg',
                          width: 32,
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Text(
                          '-',
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semibold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 6,
                    ),
                    Text(
                      '-',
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
              // Untuk menampilkan gambar
              SvgPicture.asset(
                'assets/ic_check_point.svg',
                width: 50,
              ),
            ],
          )
        ],
      ),
    );
  }
}

class CardCheckPointNew extends StatelessWidget {
  final String? checkPoint;
  final String? description;

  const CardCheckPointNew({
    super.key,
    this.checkPoint,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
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
          ]),
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 15,
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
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
          const SizedBox(
            height: 8,
          ),
          Divider(
            color: lightSecondary,
          ),
          const SizedBox(
            height: 12,
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/ic_check_point.svg',
                          width: 32,
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Text(
                          checkPoint ?? '',
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semibold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 6,
                    ),
                    Text(
                      description ?? '',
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
              // Untuk menampilkan gambar
              SvgPicture.asset(
                'assets/ic_check_point.svg',
                width: 50,
              ),
            ],
          )
        ],
      ),
    );
  }
}

class StatusAttendanceEmpty extends StatelessWidget {
  const StatusAttendanceEmpty({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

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
        top: 20,
        bottom: 20,
        left: 15,
        right: 15,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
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
                    '-',
                    style: dangerTextStyle.copyWith(
                        fontSize: 10, fontWeight: semibold),
                  ),
                ],
              )
            ],
          ),
          Row(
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
                    "-",
                    style: dangerTextStyle.copyWith(
                        fontSize: 10, fontWeight: semibold),
                  ),
                ],
              )
            ],
          ),
          Row(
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
                    '-',
                    style: dangerTextStyle.copyWith(
                        fontSize: 10, fontWeight: semibold),
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}

class StatusAttendanceLoading extends StatelessWidget {
  const StatusAttendanceLoading({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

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
        top: 20,
        bottom: 20,
        left: 15,
        right: 15,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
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
                  const Row(
                    children: [
                      Skeleton(
                        width: 50,
                        height: 12,
                      ),
                    ],
                  )
                ],
              )
            ],
          ),
          Row(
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
                  const Row(
                    children: [
                      Skeleton(
                        width: 50,
                        height: 12,
                      ),
                    ],
                  )
                ],
              )
            ],
          ),
          Row(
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
                  const Row(
                    children: [
                      Skeleton(
                        width: 50,
                        height: 12,
                      ),
                    ],
                  )
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}
