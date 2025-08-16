import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class MenuHome extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback? onTap;

  const MenuHome({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lightPrimary = getLightPrimaryColor(themeProvider.isDarkMode);
    final primaryTextStyle = getPrimaryTextStyle(themeProvider.isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 5),
        padding: const EdgeInsets.only(
          top: 20,
          bottom: 20,
          left: 16,
          right: 16,
        ),
        decoration: BoxDecoration(
          color: lightPrimary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              width: 24,
            ),
            const SizedBox(
              height: 2,
            ),
            Text(
              title,
              style: primaryTextStyle.copyWith(
                fontSize: 10,
                fontWeight: medium,
              ),
            )
          ],
        ),
      ),
    );
  }
}
