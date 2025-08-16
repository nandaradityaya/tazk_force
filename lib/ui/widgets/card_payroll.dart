import 'package:flutter/material.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class CardPayroll extends StatelessWidget {
  final int payrollId;
  final String period;
  final String name;
  final VoidCallback? onTap;

  const CardPayroll({
    super.key,
    required this.payrollId,
    required this.period,
    required this.name,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    return GestureDetector(
      onTap: onTap, // Gunakan onTap yang telah diberikan
      child: Container(
        width: double.infinity,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Gaji",
                  style: secondaryTextStyle.copyWith(fontSize: 12),
                ),
                Text(
                  name,
                  style: blackTextStyle.copyWith(
                    fontSize: 16,
                    fontWeight: medium,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              period,
              style: blackTextStyle.copyWith(
                fontSize: 12,
                fontWeight: medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
