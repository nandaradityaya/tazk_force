import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../shared/theme.dart';

class CardSmMonthlyActivity extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String total;
  final VoidCallback? onTap;

  const CardSmMonthlyActivity({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.total,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 165,
        decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 7,
                offset: const Offset(3, 3),
              ),
            ]),
        padding: const EdgeInsets.only(
          top: 16,
          bottom: 16,
          left: 16,
          right: 16,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.only(
                top: 6,
                bottom: 6,
                left: 6,
                right: 6,
              ),
              decoration: BoxDecoration(
                color: lightPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(
                imageUrl,
                width: 24,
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
                    total,
                    style: blackTextStyle.copyWith(
                      fontSize: 18,
                      fontWeight: semibold,
                    ),
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Row(
                    children: [
                      Text(
                        title,
                        style: blackTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: medium,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
