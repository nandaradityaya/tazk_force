import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/auth_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:tazk_force/ui/pages/profile/account_info_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/menu_item.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isLoading = true;
  EmployeeProfileModel? employee; // Store the employee data

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeDataByEmployeeId();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lightBackgroundColor = getBackgroundColor(themeProvider.isDarkMode);
    final primaryColor = getPrimaryColor(themeProvider.isDarkMode);

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Profil',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          automaticallyImplyLeading: false,
          backgroundColor: primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      body: detail(context),
    );
  }

  Widget detail(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final whiteColor = getWhiteColor(themeProvider.isDarkMode);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(themeProvider.isDarkMode);

    // print('$baseUrlImage${employee!.profilePhoto}');

    return ListView(
      children: [
        Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 40,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: employee != null
                                ? (employee?.profilePhoto != null
                                    ? NetworkImage(
                                        '$baseUrlImage${employee!.profilePhoto}')
                                    : const AssetImage('assets/avatar.png')
                                        as ImageProvider)
                                : const AssetImage('assets/avatar.png')
                                    as ImageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 14,
                      ),
                      Text(
                        employee != null
                            ? '${employee!.firstname} ${employee!.lastname ?? ''}'
                            : 'Employee not found',
                        style: blackTextStyle.copyWith(
                          fontSize: 18,
                          fontWeight: semibold,
                        ),
                      ),
                      const SizedBox(
                        height: 7,
                      ),
                      Text(
                        employee != null
                            ? employee!.jabatan.toString()
                            : 'No Position Available',
                        style: secondaryTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                      ),
                      const SizedBox(
                        height: 40,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: whiteColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            MenuItem(
                              icon: isDarkMode
                                  ? "assets/ic_user_dark.svg"
                                  : "assets/ic_user.svg",
                              title: "Akun",
                              onTap: () {
                                if (employee != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AccountInfoPage(employee: employee!),
                                    ),
                                  );
                                }
                              },
                            ),
                            MenuItem(
                              icon: isDarkMode
                                  ? "assets/ic_gear_dark.svg"
                                  : "assets/ic_gear.svg",
                              title: "Pengaturan",
                              onTap: () {
                                Navigator.pushNamed(context, '/setting');
                              },
                            ),
                            MenuItem(
                              icon: isDarkMode
                                  ? "assets/ic_key_dark.svg"
                                  : "assets/ic_key.svg",
                              title: "Ubah Kata Sandi",
                              onTap: () {
                                Navigator.pushNamed(
                                    context, '/change-password');
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: whiteColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            showModalBottomSheet<void>(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (BuildContext context) {
                                return Container(
                                  height: 220,
                                  decoration: BoxDecoration(
                                    color: whiteColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(50),
                                      topRight: Radius.circular(50),
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          'Keluar',
                                          style: blackTextStyle.copyWith(
                                            fontSize: 18,
                                            fontWeight: semibold,
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        const Text(
                                            'Apakah Anda yakin ingin keluar?'),
                                        const SizedBox(height: 24),
                                        Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: defaultMargin),
                                          child: CustomFilledButton(
                                            title: "Keluar",
                                            color: dangerColor,
                                            onPressed: () async {
                                              // Panggil fungsi logout untuk menghapus data sesi
                                              await AuthService().logOut();

                                              // Arahkan pengguna ke halaman login dan hapus semua route sebelumnya
                                              Navigator.pushNamedAndRemoveUntil(
                                                  context,
                                                  '/sign-in',
                                                  (route) => false);
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 32),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            shadowColor: Colors.transparent,
                            backgroundColor: Colors.transparent,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                'assets/ic_logout.svg',
                                width: 24,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                "Keluar",
                                style: dangerTextStyle.copyWith(
                                  fontSize: 14,
                                  fontWeight: semibold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        'Application Version 6.4',
                        style: secondaryTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: semibold,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
