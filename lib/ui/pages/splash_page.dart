import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/auth/auth_bloc.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:flutter/material.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackgroundColor,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false);
          }

          if (state is AuthFailed) {
            Navigator.pushNamedAndRemoveUntil(
                context, '/sign-in', (route) => false);
          }
        },
        child: Center(
          child: Container(
            width: 200,
            height: 93,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/splash_tazkforce.png'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
