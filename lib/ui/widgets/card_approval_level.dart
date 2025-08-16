import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardApprovalLevel extends StatelessWidget {
  final String fullname;
  final String isApprove;
  final String isApproveOn;
  final String isApproveNote;
  final Color textColor;

  const CardApprovalLevel({
    super.key,
    required this.fullname,
    required this.isApprove,
    required this.isApproveOn,
    required this.isApproveNote,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    String formatDate(DateTime? date) {
      if (date == null) return ''; // Handle null date
      return DateFormat('dd MMM yyyy').format(date);
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                fullname,
                style:
                    blackTextStyle.copyWith(fontSize: 16, fontWeight: medium),
              ),
              Text(
                isApprove,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: semibold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isApproveNote,
                  style: secondaryTextStyle.copyWith(
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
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
                    isApproveOn, // Ganti dengan teks atau format yang sesuai
                    style: secondaryTextStyle.copyWith(fontSize: 12),
                  )
                ],
              ),
            ],
          ),
          Divider(
            color: secondaryColor,
            thickness: 0.5,
          ),
        ],
      ),
    );
  }
}
