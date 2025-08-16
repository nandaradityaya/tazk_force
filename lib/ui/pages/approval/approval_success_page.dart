import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';

class ApprovalSuccessPage extends StatelessWidget {
  const ApprovalSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/ic_success.svg',
                width: 120,
              ),
              const SizedBox(
                height: 30,
              ),
              Text(
                'Persetujuan Berhasil',
                style: blackTextStyle.copyWith(
                  fontSize: 20,
                  fontWeight: semibold,
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Persetujuan selesai. Permintaan telah berhasil diterima!",
                style: secondaryTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: semibold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 50,
              ),
              CustomFilledButton(
                title: 'Kembali',
                color: primaryColor,
                onPressed: () {
                  Navigator.popAndPushNamed(context, '/home');
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
