import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tazk_force/shared/thousand_separator.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CustomTextFormField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;

  const CustomTextFormField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Container(
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(12),
          child: TextFormField(
            controller: controller,
            style: blackTextStyle.copyWith(
              fontSize: 14,
              fontWeight: regular,
            ),
            decoration: InputDecoration.collapsed(
              hintText: hintText,
              hintStyle: secondaryTextStyle,
            ),
          ),
        )
      ],
    );
  }
}

class CustomTextFormFieldDisabled extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;

  const CustomTextFormFieldDisabled({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Container(
          decoration: BoxDecoration(
            color: isDarkMode
                ? const Color.fromARGB(184, 58, 58, 58)
                : const Color.fromARGB(185, 228, 228, 228),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(12),
          child: TextFormField(
            controller: controller,
            enabled: false,
            style: blackTextStyle.copyWith(
              fontSize: 14,
              fontWeight: regular,
            ),
            decoration: InputDecoration.collapsed(
              hintText: hintText,
              hintStyle: secondaryTextStyle,
            ),
          ),
        )
      ],
    );
  }
}

class CustomNumberFormField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;

  const CustomNumberFormField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: blackTextStyle.copyWith(
            fontSize: 14,
            fontWeight: medium,
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Container(
          decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(12),
          child: TextFormField(
            controller: controller,
            style: blackTextStyle.copyWith(
              fontSize: 14,
              fontWeight: regular,
            ),
            decoration: InputDecoration.collapsed(
              hintText: hintText,
              hintStyle: secondaryTextStyle,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              ...?inputFormatters,
              ThousandSeparatorFormatter(),
            ],
          ),
        )
      ],
    );
  }
}
