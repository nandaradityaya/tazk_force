import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/shared/theme_provider.dart';

import '../../shared/theme.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class MenuItem extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback? onTap;

  const MenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final blackColor = getBlackColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    icon,
                    width: 21,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    title,
                    style: blackTextStyle.copyWith(
                        fontSize: 14, fontWeight: semibold),
                  ),
                ],
              ),
              Icon(
                Icons.chevron_right,
                color: blackColor,
              ),
            ],
          ),
          const SizedBox(
            height: 12,
          ),
          const Divider(),
          const SizedBox(
            height: 14,
          ),
        ],
      ),
    );
  }
}
