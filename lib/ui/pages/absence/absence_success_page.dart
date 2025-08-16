import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AbsenceSuccessPage extends StatelessWidget {
  const AbsenceSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);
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
                'Check-in berhasil',
                style: blackTextStyle.copyWith(
                  fontSize: 20,
                  fontWeight: semibold,
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Senang sekali Anda hadir. Mari jadikan hari ini produktif!",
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
