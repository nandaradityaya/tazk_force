import 'package:flutter/material.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onPressed;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final primaryColor = getPrimaryColor(isDarkMode);

    return AppBar(
      centerTitle: true,
      title: Padding(
        padding: const EdgeInsets.only(top: 24.0),
        child: Text(
          title,
          style: whiteTextStyle.copyWith(
            fontSize: 16,
            fontWeight: semibold,
            letterSpacing: 1,
          ),
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.only(top: 20.0),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          color: whiteColor,
          iconSize: 14,
          onPressed: onPressed,
        ),
      ),
      backgroundColor: primaryColor,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
      ),
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(90.0); // Mengembalikan ukuran AppBar
}
