import 'package:flutter/material.dart';

import '../../shared/theme.dart';

class CustomBadge extends StatelessWidget {
  final String title;
  final Color backgroundColor;
  final TextStyle titleColor;

  const CustomBadge({
    super.key,
    required this.title,
    required this.backgroundColor,
    required this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        title,
        style: titleColor.copyWith(
          fontSize: 10,
          fontWeight: semibold,
        ),
      ),
    );
  }
}
