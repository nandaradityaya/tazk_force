import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';

class CustomProgressBar extends StatelessWidget {
  const CustomProgressBar({
    super.key,
    required this.width,
    required this.height,
    required this.progress,
  });

  final double width;
  final double height;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: lightSecondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          Container(
            width: width * progress,
            height: height,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          // Align(
          //   alignment: Alignment.center,
          //   child: Text(
          //     '${(progress).toInt()}',
          //     style: whiteTextStyle.copyWith(
          //       fontSize: 12,
          //       fontWeight: semibold,
          //     ),
          //   ),
          // )
        ],
      ),
    );
  }
}
