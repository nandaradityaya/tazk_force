import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/ui/widgets/skeleton.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardMonthlyActivity extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String total;
  final VoidCallback? onTap;

  const CardMonthlyActivity({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.total,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);
    final lightPrimary = getLightPrimaryColor(themeProvider.isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          top: 16,
          bottom: 16,
          left: 16,
          right: 16,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.only(
                top: 6,
                bottom: 6,
                left: 6,
                right: 6,
              ),
              decoration: BoxDecoration(
                color: lightPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(
                imageUrl,
                width: 24,
              ),
            ),
            const SizedBox(
              width: 14,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  total,
                  style: blackTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(
                  height: 2,
                ),
                Row(
                  children: [
                    Text(
                      title,
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: medium,
                      ),
                    ),
                  ],
                )
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class CardLoadingMonthlyActivity extends StatelessWidget {
  final String imageUrl;

  const CardLoadingMonthlyActivity({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final lightPrimary = getLightPrimaryColor(themeProvider.isDarkMode);

    return GestureDetector(
      child: Container(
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
          top: 16,
          bottom: 16,
          left: 16,
          right: 16,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.only(
                top: 6,
                bottom: 6,
                left: 6,
                right: 6,
              ),
              decoration: BoxDecoration(
                color: lightPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(
                imageUrl,
                width: 24,
              ),
            ),
            const SizedBox(
              width: 14,
            ),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 30, height: 20),
                SizedBox(
                  height: 2,
                ),
                Row(
                  children: [Skeleton(width: 55, height: 20)],
                )
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
