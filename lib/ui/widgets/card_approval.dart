import 'package:flutter/material.dart';
import '../../shared/theme.dart';

class CardBusinessTripApproval extends StatelessWidget {
  final String name;
  final String date;
  final Color backgroundBadge;
  final String textBadge;
  final TextStyle colorTextBadge;
  final String location;
  final VoidCallback? onTap;

  const CardBusinessTripApproval({
    super.key,
    required this.name,
    required this.date,
    required this.backgroundBadge,
    required this.textBadge,
    required this.colorTextBadge,
    required this.location,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: semibold,
                      ),
                    ),
                    Text(
                      name,
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      location,
                      style: secondaryTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: semibold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: backgroundBadge,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    textBadge,
                    style: colorTextBadge.copyWith(
                      fontSize: 10,
                      fontWeight: semibold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(
              color: secondaryColor,
              thickness: 0.5,
            ),
          ],
        ),
      ),
    );
  }
}
