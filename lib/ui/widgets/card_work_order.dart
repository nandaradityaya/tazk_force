import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardWorkOrder extends StatelessWidget {
  final int idWorkorder;
  final String title;
  final String status;
  final Color textColorStatus; // ✅ ubah dari String ke Color
  final String targetValue;
  final String pic;
  final String dateStart;
  final double target;
  final double realisasi;
  final String realisasiValue;
  final VoidCallback? onTap;

  const CardWorkOrder({
    super.key,
    required this.idWorkorder,
    required this.title,
    required this.status,
    required this.textColorStatus, // ✅ Color di sini
    required this.targetValue,
    required this.pic,
    required this.dateStart,
    required this.target,
    required this.realisasi,
    required this.realisasiValue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final secondaryTextStyle = getSecondaryTextStyle(isDarkMode);

    double progressWidth = 0.0;
    if (target > 0) {
      progressWidth = 310 * (realisasi / target);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 132,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: whiteColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: blackTextStyle.copyWith(
                    fontSize: 16,
                    fontWeight: medium,
                  ),
                ),
                Text(
                  status.toLowerCase(),
                  style: TextStyle(
                    color: textColorStatus, // ✅ langsung Color
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 310,
                  height: 10,
                  decoration: BoxDecoration(
                    color: lightSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      Container(
                        width: progressWidth,
                        height: 10,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "$realisasiValue / $targetValue",
                  style: secondaryTextStyle.copyWith(
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/ic_user.svg',
                      height: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      pic,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/ic_calendar_secondary.svg',
                      height: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dateStart,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
