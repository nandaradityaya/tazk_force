import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/overtime_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/ui/widgets/skeleton.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardOvertimeApproval extends StatefulWidget {
  final VoidCallback? onTap;
  final OvertimeModel overtime;

  const CardOvertimeApproval({
    super.key,
    this.onTap,
    required this.overtime,
  });

  @override
  State<CardOvertimeApproval> createState() => _CardOvertimeApprovalState();
}

class _CardOvertimeApprovalState extends State<CardOvertimeApproval> {
  bool isLoading = false;
  EmployeeModel? employee;
  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    setState(() {
      isLoading = true;
    });
    final data =
        await fetchRelaionEmployeeData(widget.overtime.employeeId.toString());
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    String formatDate(DateTime? date) {
      if (date == null) return ''; // Handle null date
      return DateFormat('dd MMM yyyy').format(date);
    }

    // Set background and text color based on overtime.isApprove
    Color backgroundBadge;
    Color textBadgeColor;
    String badgeText;

    if (widget.overtime.isApprove == null) {
      backgroundBadge =
          lightWarning; // Assuming lightWarning is defined in your theme
      textBadgeColor = warningColor;
      badgeText = 'Menunggu'; // Status when isApprove is null
    } else if (widget.overtime.isApprove == 0) {
      backgroundBadge = lightWarning;
      textBadgeColor = warningColor;
      badgeText = 'Menunggu'; // Status for isApprove == 0
    } else if (widget.overtime.isApprove == 1) {
      backgroundBadge = lightSuccess;
      textBadgeColor = successColor;
      badgeText = 'Diterima'; // Status for isApprove == 1
    } else if (widget.overtime.isApprove == 2) {
      backgroundBadge = lightDanger;
      textBadgeColor = dangerColor;
      badgeText = 'Ditolak'; // Status for isApprove == 1
    } else {
      backgroundBadge =
          lightDanger; // Define a color for rejected or unknown status
      textBadgeColor = secondaryColor;
      badgeText =
          'Unknown'; // Assuming isApprove == 2 is for rejected, or adjust as necessary
    }

    return GestureDetector(
      onTap: () {
        // // Navigasi ke halaman detail overtime dan kirimkan data overtime
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) =>
        //         OvertimeDetailApprovalPage(overtime: widget.overtime),
        //   ),
        // );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isLoading
                        ? const Column(
                            children: [
                              Skeleton(
                                width: 100,
                                height: 16,
                              ),
                              SizedBox(height: 4),
                            ],
                          )
                        : Text(
                            employee != null
                                ? '${employee!.firstname} ${employee!.lastname}'
                                : 'Mohon tunggu...',
                            style: blackTextStyle.copyWith(
                              fontSize: 16,
                              fontWeight: semibold,
                            ),
                          ),
                    isLoading
                        ? const Skeleton(
                            width: 80,
                            height: 14,
                          )
                        : Text(
                            formatDate(widget.overtime.dateStart),
                            style: secondaryTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: semibold,
                            ),
                          ),
                    const SizedBox(
                      height: 4,
                    ),
                  ],
                ),
                isLoading
                    ? const Skeleton(
                        width: 90,
                        height: 16,
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: backgroundBadge,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          badgeText, // Use the updated badge text
                          style: TextStyle(
                            color: textBadgeColor,
                            fontSize: 10,
                            fontWeight: semibold,
                          ),
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(
              color: secondaryColor,
              thickness: 0.5,
            ),
          ],
        ),
      ),
    );
  }
}
