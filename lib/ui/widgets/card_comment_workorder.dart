import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardCommentWorkorder extends StatelessWidget {
  final int idWorkorderComment;
  final String comment;
  final String date;
  final String name;
  final VoidCallback? onTap;

  const CardCommentWorkorder({
    super.key,
    required this.idWorkorderComment,
    required this.comment,
    required this.date,
    required this.name,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final secondaryTextStyle = getSecondaryTextStyle(isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: whiteColor,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              comment,
              style: blackTextStyle.copyWith(
                fontSize: 12,
                fontWeight: medium,
              ),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  name,
                  style: secondaryTextStyle.copyWith(
                    fontSize: 12,
                  ),
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/ic_calendar_secondary.svg',
                      height: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      date,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
