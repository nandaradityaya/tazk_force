import 'package:flutter/material.dart';

import '../../shared/theme.dart';

class ComingSoon extends StatelessWidget {
  const ComingSoon({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "Coming Soon...",
        style: blackTextStyle.copyWith(
          fontSize: 18,
          fontWeight: semibold,
        ),
      ),
    );
  }
}
