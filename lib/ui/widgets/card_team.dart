import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardTeam extends StatelessWidget {
  final String name;
  final String jabatan;
  final String checkIn;
  final String checkOut;

  const CardTeam({
    super.key,
    required this.name,
    required this.jabatan,
    required this.checkIn,
    required this.checkOut,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);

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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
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
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: whiteColor,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.check_circle,
                        color: greenColor,
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 150, // Batasi lebar maksimum untuk teks
                    child: Text(
                      name,
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: medium,
                      ),
                      overflow: TextOverflow
                          .ellipsis, // Potong teks yang terlalu panjang
                      maxLines: 1, // Tampilkan hanya 1 baris
                    ),
                  ),
                  SizedBox(
                    width: 150, // Sesuaikan lebar untuk jabatan
                    child: Text(
                      jabatan,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              SvgPicture.asset(
                isDarkMode
                    ? 'assets/ic_building_dark.svg'
                    : 'assets/ic_building.svg',
                width: 12,
              ),
              const SizedBox(width: 8),
              Text(
                checkIn,
                style: successTextStyle.copyWith(
                  fontSize: 11,
                  fontWeight: semibold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                checkOut,
                style: successTextStyle.copyWith(
                  fontSize: 11,
                  fontWeight: semibold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
