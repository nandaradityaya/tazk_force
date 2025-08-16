import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';
// import 'package:tazk_force/ui/widgets/button.dart';
// import 'package:tazk_force/ui/widgets/coming_soon.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final primaryColor = getPrimaryColor(themeProvider.isDarkMode);
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);
    final isDarkMode = themeProvider.isDarkMode;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Pengaturan',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              color: whiteColor,
              iconSize: 14,
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          backgroundColor: isDarkMode ? darkColor : primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      // body: Stack(
      //   children: [
      //     const ComingSoon(),
      //     Align(
      //       alignment: Alignment.bottomCenter,
      //       child: Container(
      //         width: double.infinity,
      //         margin: const EdgeInsets.only(bottom: 20),
      //         padding: const EdgeInsets.symmetric(horizontal: 20.0),
      //         child: CustomFilledButton(
      //           title: 'Kembali',
      //           color: secondaryColor,
      //           onPressed: () {
      //             Navigator.pop(context);
      //           },
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Dark Mode",
              style: blackTextStyle.copyWith(
                fontSize: 14,
              ),
            ),
            Switch(
              activeColor: primaryColor,
              value: themeProvider.isDarkMode,
              onChanged: (value) {
                themeProvider.toggleTheme();
              },
            ),
          ],
        ),
      ),
    );
  }
}
