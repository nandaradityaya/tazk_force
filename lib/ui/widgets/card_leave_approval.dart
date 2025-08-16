import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/leave_model.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardLeaveApproval extends StatelessWidget {
  final VoidCallback? onTap;
  final LeaveModel leave;

  const CardLeaveApproval({
    super.key,
    this.onTap,
    required this.leave,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    String formatDate(DateTime? date) {
      if (date == null) return ''; // Handle null date
      return DateFormat('dd MMM yyyy').format(date);
    }

    // Set background and text color based on leave.isApprove
    Color backgroundBadge;
    Color textBadgeColor;
    String badgeText;

    if (leave.isApprove == 0) {
      backgroundBadge =
          lightWarning; // Assuming lightWarning is defined in your theme
      textBadgeColor = warningColor;
      badgeText = 'Menunggu'; // Text for pending status
    } else if (leave.isApprove == 1) {
      backgroundBadge =
          lightSuccess; // Assuming lightSuccess is defined in your theme
      textBadgeColor = successColor;
      badgeText = 'Diterima'; // Text for approved status
    } else if (leave.isApprove == 2) {
      backgroundBadge =
          lightDanger; // Assuming lightSuccess is defined in your theme
      textBadgeColor = dangerColor;
      badgeText = 'Ditolak'; // Text for approved status
    } else {
      backgroundBadge =
          secondaryColor; // Default color if isApprove is neither 0 nor 1
      textBadgeColor = secondaryColor;
      badgeText = 'Unknown'; // Fallback text
    }

    return GestureDetector(
      // onTap: () {
      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => LeaveDetailApprovalPage(leave: leave),
      //     ),
      //   );
      // },
      onTap: () {},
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
                    Text(
                      '${leave.firstname} ${leave.lastname}',
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                    Text(
                      '${formatDate(leave.dateStart)} - ${formatDate(leave.dateEnd)}',
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      leave.leaveType.toString(),
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: semibold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
