import 'package:flutter/material.dart';

import '../../shared/theme.dart';

class LeaveBalance extends StatelessWidget {
  final String title;
  final String total;
  final Color color;

  const LeaveBalance({
    super.key,
    required this.title,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(
          width: 8,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: secondaryTextStyle.copyWith(
                  fontSize: 16, fontWeight: semibold),
            ),
            Text(
              total,
              style:
                  blackTextStyle.copyWith(fontSize: 16, fontWeight: semibold),
            ),
          ],
        )
      ],
    );
  }
}
