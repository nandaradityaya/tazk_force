import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/auth/auth_bloc.dart';
import 'package:tazk_force/models/sign_in_form_model.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:flutter/material.dart';

import '../widgets/forms.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final usernameController = TextEditingController(text: '');
  final passwordController = TextEditingController(text: '');

  bool validate() {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      return false;
    } else {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final primaryTextStyle = getPrimaryTextStyle(isDarkMode);

    Widget footer() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Application Version 6.4',
            style: secondaryTextStyle.copyWith(
              fontSize: 12,
              fontWeight: semibold,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailed) {
            showCustomSnackbarDanger(context, state.e);
          }

          if (state is AuthSuccess) {
            Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false);
          }

          if (state is AuthChangePasswordRequired) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/change-password',
              (route) => false,
            );
            showCustomSnackbarDanger(context, 'Mohon perbarui password anda!');
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 130,
                    height: 68,
                    margin: const EdgeInsets.only(
                      top: 100,
                      bottom: 55,
                    ),
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/splash_tazkforce.png'),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Selamat datang.\nMari bekerja dengan baik.',
                style: primaryTextStyle.copyWith(
                  fontSize: 24,
                  fontWeight: bold,
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Container(
                // padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomFormField(
                      title: 'Username',
                      controller: usernameController,
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    CustomFormField(
                      title: 'Password',
                      controller: passwordController,
                      obscuretext: true,
                      hasIcon: true,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    CustomFilledButton(
                      title: 'Masuk',
                      color: primaryColor,
                      onPressed: () {
                        if (validate()) {
                          context
                              .read<AuthBloc>()
                              .add(AuthLogin(SignInFormModel(
                                username: usernameController.text,
                                password: passwordController.text,
                              )));
                        } else {
                          showCustomSnackbarDanger(
                              context, 'Mohon isi semua kolom!');
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 160,
              ),
              footer(),
            ],
          );
        },
      ),
    );
  }
}
