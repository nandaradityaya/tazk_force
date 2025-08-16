import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/auth/auth_bloc.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class ChangePasswordPage extends StatelessWidget {
  ChangePasswordPage({super.key});

  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Ubah Kata Sandi',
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
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (route) => false,
                );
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
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthChangePasswordLoading) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Mengubah kata sandi...")),
            );
          } else if (state is AuthChangePasswordSuccess) {
            showCustomSnackbarSuccessBottom(
                context, 'Kata sandi berhasil diubah');
            Navigator.pushNamed(context, '/action-success');
          } else if (state is AuthChangePasswordFailed) {
            showCustomSnackbarDangerBottom(context, state.e);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(defaultMargin),
          child: Column(
            children: [
              CustomTextFormField(
                controller: currentPasswordController,
                label: 'Kata Sandi Saat Ini',
                hintText: 'Masulkan Kata Sandi Saat Ini...',
              ),
              const SizedBox(height: 16),
              CustomTextFormField(
                controller: newPasswordController,
                label: 'Kata Sandi Baru',
                hintText: 'Masukkan Kata Sandi Baru...',
              ),
              const SizedBox(height: 24),
              CustomFilledButton(
                color: primaryColor,
                title: "Kirim",
                onPressed: () {
                  final currentPassword = currentPasswordController.text;
                  final newPassword = newPasswordController.text;

                  if (currentPassword.isEmpty || newPassword.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Silakan isi semua kolom")),
                    );
                    return;
                  }

                  // Regular expression untuk validasi password
                  String passwordPattern =
                      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&#_])[A-Za-z\d@$!%*?&#_]{8,}$';

                  RegExp regExp = RegExp(passwordPattern);

                  if (!regExp.hasMatch(newPassword)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              "Password harus mengandung karakter spesial, huruf besar, huruf kecil, angka, dan minimal 8 karakter")),
                    );
                    return;
                  }

                  // Lanjutkan dengan proses perubahan password jika validasi berhasil
                  context.read<AuthBloc>().add(
                        AuthChangePassword(currentPassword, newPassword),
                      );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
