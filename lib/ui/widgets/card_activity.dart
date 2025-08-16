import 'package:flutter/material.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardActivity extends StatelessWidget {
  final String date;
  // final Color backgroundBadge;
  // final String textBadge;
  // final TextStyle colorTextBadge;
  final VoidCallback? onTap;

  const CardActivity({
    super.key,
    required this.date,
    // required this.backgroundBadge,
    // required this.textBadge,
    // required this.colorTextBadge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 85,
        margin: const EdgeInsets.only(
          bottom: 12,
        ),
        decoration: BoxDecoration(
          color: whiteColor, // Mengatur warna background menjadi whiteColor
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
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Tanggal",
                  style: secondaryTextStyle.copyWith(
                    fontSize: 12,
                  ),
                ),
                Text(
                  date,
                  style: blackTextStyle.copyWith(
                    fontSize: 16,
                    fontWeight: medium,
                  ),
                ),
              ],
            ),
            // const Spacer(),
            // Container(
            //   padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            //   decoration: BoxDecoration(
            //     color: backgroundBadge,
            //     borderRadius: BorderRadius.circular(100),
            //   ),
            //   child: Text(
            //     textBadge,
            //     style: colorTextBadge.copyWith(
            //       fontSize: 10,
            //       fontWeight: semibold,
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
