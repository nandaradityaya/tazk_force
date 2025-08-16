import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardBirthday extends StatelessWidget {
  final String name;
  final String jabatan;

  const CardBirthday({
    super.key,
    required this.name,
    required this.jabatan,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    return Container(
      width: double.infinity,
      height: 90,
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: whiteColor, // Mengatur warna background menjadi whiteColor
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: AssetImage("assets/avatar.png"),
              ),
            ),
          ),
          const SizedBox(
            width: 14,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: blackTextStyle.copyWith(
                    fontSize: 16,
                    fontWeight: medium,
                  ),
                ),
                Text(
                  jabatan,
                  style: secondaryTextStyle.copyWith(
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis, // Menambahkan ellipsis
                  maxLines: 1, // Membatasi hanya satu baris
                ),
              ],
            ),
          ),
          SvgPicture.asset(
            'assets/ic_party.svg',
            width: 24,
          ),
        ],
      ),
    );
  }
}
