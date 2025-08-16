import 'package:flutter/material.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class TitleMenu extends StatelessWidget {
  final String title;

  const TitleMenu({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    return Text(
      title,
      style: blackTextStyle.copyWith(
        fontSize: 18,
        fontWeight: semibold,
      ),
    );
  }
}
