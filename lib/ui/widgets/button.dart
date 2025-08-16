import 'package:flutter/material.dart';

import '../../shared/theme.dart';

class CustomFilledButton extends StatelessWidget {
  final String title;
  final double width;
  final double height;
  final Color color;
  final VoidCallback? onPressed;
  final bool isLoading;

  const CustomFilledButton({
    super.key,
    required this.title,
    required this.color,
    this.width = double.infinity,
    this.height = 54,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            )),
        child: isLoading
            ? const CircularProgressIndicator(
                color: Colors.white, // Set loading color
              )
            : Text(
                title,
                style: whiteTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: semibold,
                ),
              ),
      ),
    );
  }
}

class CustomTextButton extends StatelessWidget {
  final String title;
  final double height;
  final VoidCallback? onPressed;

  const CustomTextButton({
    super.key,
    required this.title,
    this.height = 24,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
        ),
        child: Text(
          title,
          style: primaryTextStyle.copyWith(
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
