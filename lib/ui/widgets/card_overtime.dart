import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/overtime_model.dart';
import 'package:tazk_force/ui/pages/overtime/overtime_detail_page.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class CardOvertime extends StatelessWidget {
  final VoidCallback? onTap;
  final OvertimeModel overtime;

  const CardOvertime({
    super.key,
    this.onTap,
    required this.overtime,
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

    // Set background and text color based on overtime.isApprove
    Color backgroundBadge;
    Color textBadgeColor;
    String badgeText;

    if (overtime.isApprove == null) {
      backgroundBadge =
          lightWarning; // Assuming lightWarning is defined in your theme
      textBadgeColor = warningColor;
      badgeText = 'Menunggu'; // Status when isApprove is null
    } else if (overtime.isApprove == 0) {
      backgroundBadge = lightWarning;
      textBadgeColor = warningColor;
      badgeText = 'Menunggu'; // Status for isApprove == 0
    } else if (overtime.isApprove == 1) {
      backgroundBadge = lightSuccess;
      textBadgeColor = successColor;
      badgeText = 'Diterima'; // Status for isApprove == 1
    } else if (overtime.isApprove == 2) {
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
        // Navigasi ke halaman detail overtime dan kirimkan data overtime
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OvertimeDetailPage(overtime: overtime),
          ),
        );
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
                    Text(
                      "Lembur",
                      style: secondaryTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: semibold,
                      ),
                    ),
                    Text(
                      formatDate(overtime.dateStart),
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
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
