import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import '../../models/absence_model.dart';
import '../../services/absence_service.dart';
import '../../shared/theme.dart';

class StatusAttendance extends StatefulWidget {
  final int employeeId;

  const StatusAttendance({
    super.key,
    required this.employeeId,
  });

  @override
  State<StatusAttendance> createState() => _StatusAttendanceState();
}

class _StatusAttendanceState extends State<StatusAttendance> {
  String checkInHour = '—';
  String checkOutHour = '—';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLastAttendance();
  }

  Future<void> fetchLastAttendance() async {
    setState(() {
      isLoading = true;
    });

    try {
      final absenceService = AbsenceService();
      AbsenceModel? lastAbsence =
          await absenceService.getLastAbsence(widget.employeeId);
      if (lastAbsence != null) {
        setState(() {
          checkInHour = lastAbsence.checkIn != null
              ? DateFormat('HH:mm').format(lastAbsence.checkIn!)
              : '—';
          checkOutHour = lastAbsence.checkOut != null
              ? DateFormat('HH:mm').format(lastAbsence.checkOut!)
              : '—';
        });
      }
    } catch (e) {
      print('Error fetching last attendance: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Container(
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
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildCheckInColumn(),
                buildCheckOutColumn(),
              ],
            ),
          );
  }

  Widget buildCheckInColumn() {
    return Row(
      children: [
        SvgPicture.asset(
          'assets/ic_clockin_widget.svg',
          width: 35,
        ),
        const SizedBox(width: 10),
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
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  checkInHour,
                  style: successTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'WIB',
                  style: secondaryTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
              ],
            )
          ],
        ),
      ],
    );
  }

  Widget buildCheckOutColumn() {
    return Row(
      children: [
        SvgPicture.asset(
          'assets/ic_clockout_widget.svg',
          width: 35,
        ),
        const SizedBox(width: 10),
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
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  checkOutHour,
                  style: successTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'WIB',
                  style: secondaryTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
              ],
            )
          ],
        ),
      ],
    );
  }
}
