import 'package:flutter/material.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardReimbursement extends StatelessWidget {
  final String date;
  final Color backgroundBadge;
  final String textBadge;
  final TextStyle colorTextBadge;
  final String description;
  final VoidCallback? onTap;

  const CardReimbursement({
    super.key,
    required this.date,
    required this.backgroundBadge,
    required this.textBadge,
    required this.colorTextBadge,
    required this.description,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      description,
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      date,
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
                    textBadge,
                    style: colorTextBadge.copyWith(
                      fontSize: 10,
                      fontWeight: semibold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
