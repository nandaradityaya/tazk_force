import 'package:flutter/material.dart';

import '../../shared/theme.dart';

class CustomText extends StatelessWidget {
  final String title;
  final TextStyle titleColor;

  const CustomText({
    super.key,
    required this.title,
    required this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: titleColor.copyWith(
        fontSize: 14,
        fontWeight: semibold,
      ),
    );
  }
}
