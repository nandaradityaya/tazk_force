import 'package:another_flushbar/flushbar.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:flutter/material.dart';

// bikin di folder shared agar reusable dan dapat digunakan di halaman mana pun
void showCustomSnackbarDanger(BuildContext context, String Message) {
  Flushbar(
    message: Message,
    flushbarPosition: FlushbarPosition.TOP,
    backgroundColor: redColor,
    duration: const Duration(
      seconds: 2,
    ),
  ).show(context);
}

void showCustomSnackbarSuccess(BuildContext context, String Message) {
  Flushbar(
    message: Message,
    flushbarPosition: FlushbarPosition.TOP,
    backgroundColor: greenColor,
    duration: const Duration(
      seconds: 2,
    ),
  ).show(context);
}

void showCustomSnackbarDangerBottom(BuildContext context, String Message) {
  Flushbar(
    message: Message,
    flushbarPosition: FlushbarPosition.BOTTOM,
    backgroundColor: dangerColor,
    duration: const Duration(
      seconds: 2,
    ),
  ).show(context);
}

void showCustomSnackbarSuccessBottom(BuildContext context, String Message) {
  Flushbar(
    message: Message,
    flushbarPosition: FlushbarPosition.BOTTOM,
    backgroundColor: successColor,
    duration: const Duration(
      seconds: 2,
    ),
  ).show(context);
}
