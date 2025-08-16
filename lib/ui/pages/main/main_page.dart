import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:tazk_force/ui/pages/main/attendance_page.dart';
import 'package:tazk_force/ui/pages/main/contact_page.dart';
import 'package:tazk_force/ui/pages/main/home_page.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/main/my_team_page.dart';
import 'package:tazk_force/ui/pages/main/profile_page.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/pages/main/workorder_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex =
      0; // agar ketika membuka main page maka yg di tampilkan adalah home page, valuenya adalah home page = 0, chat = 1, wishlist = 2, profile = 3

  @override
  Widget build(BuildContext context) {
    Widget attendanceButton() {
      return FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/absence');
        },
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset(
            'assets/ic_attendance.png',
            width: 34,
          ),
        ),
      );
    }

    Widget customBottomNav() {
      final themeProvider = Provider.of<ThemeProvider>(context);
      final whiteColor = getWhiteColor(themeProvider.isDarkMode);
      final blackColor = getBlackColor(themeProvider.isDarkMode);
      final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

      return BottomNavigationBar(
          selectedItemColor: primaryColor,
          unselectedItemColor: blackColor,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: primaryTextStyle.copyWith(
            fontSize: 12,
            fontWeight: semibold,
          ),
          unselectedLabelStyle: blackTextStyle.copyWith(
            fontSize: 12,
            fontWeight: medium,
          ),
          backgroundColor: whiteColor,
          currentIndex: currentIndex,
          onTap: (value) {
            setState(() {
              currentIndex = value;
            });
          },
          type: BottomNavigationBarType.fixed, // untuk merapihkan icon
          items: [
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/ic_home.png',
                width: 24,
                color: currentIndex == 0 ? primaryColor : null,
              ),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/ic_team.png',
                  width: 24, color: currentIndex == 1 ? primaryColor : null),
              label: 'Kontak',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/ic_attendance.png',
                  width: 24, color: whiteColor),
              label: 'Absensi',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/ic_workorder.png',
                  width: 24, color: currentIndex == 3 ? primaryColor : null),
              label: 'Workorder',
            ),
            BottomNavigationBarItem(
              icon: Image.asset('assets/ic_user.png',
                  width: 21, color: currentIndex == 4 ? primaryColor : null),
              label: 'Profil',
            ),
          ]);
    }

    Widget body() {
      switch (currentIndex) {
        case 0:
          return const HomePage();
          break;

        case 1:
          return const ContactPage();
          break;

        case 2:
          return const AttendancePage();
          break;

        case 3:
          return const WorkorderPage();
          break;

        case 4:
          return const ProfilePage();
          break;

        default:
          return const HomePage();
          break;
      }
    }

    return Scaffold(
      backgroundColor:
          currentIndex == 0 ? lightBackgroundColor : lightBackgroundColor,
      floatingActionButton: attendanceButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: customBottomNav(),
      body: body(),
      resizeToAvoidBottomInset: false,
    );
  }
}
