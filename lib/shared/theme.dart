import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const double defaultMargin = 20.0;

// Colors for Light Theme
Color whiteColor = const Color(0xffFFFFFF);
Color blackColor = const Color(0xff333333);
Color darkColor = const Color(0xff1C1D1F);
Color secondaryColor = const Color(0xff828282);
Color primaryColor = const Color(0xff1544D7);
Color lightPrimary = primaryColor.withOpacity(0.15);
Color lightDanger = dangerColor.withOpacity(0.15);
Color lightWarning = warningColor.withOpacity(0.15);
Color lightSuccess = successColor.withOpacity(0.15);
Color lightSecondary = const Color(0xffECECEC);
Color successColor = const Color(0xff4AB629);
Color warningColor = const Color(0xffFFC107);
Color dangerColor = const Color(0xffDC3545);
Color greenColor = const Color(0xff4DC749);
Color pinkColor = const Color(0xffFE6A5E);
Color redColor = const Color(0xffFF2566);

Color lightBackgroundColor = const Color(0xffF6F6F9);
Color darkBackgroundColor = const Color(0xff0E0E0E);

// Light Theme TextStyles
TextStyle blackTextStyle = GoogleFonts.manrope(color: blackColor);
TextStyle whiteTextStyle = GoogleFonts.manrope(color: whiteColor);
TextStyle secondaryTextStyle = GoogleFonts.manrope(color: secondaryColor);
TextStyle primaryTextStyle = GoogleFonts.manrope(color: primaryColor);
TextStyle warningTextStyle = GoogleFonts.manrope(color: warningColor);
TextStyle dangerTextStyle = GoogleFonts.manrope(color: dangerColor);
TextStyle successTextStyle = GoogleFonts.manrope(color: successColor);

FontWeight light = FontWeight.w300;
FontWeight regular = FontWeight.w400;
FontWeight medium = FontWeight.w500;
FontWeight semibold = FontWeight.w600;
FontWeight bold = FontWeight.w700;
FontWeight extrabold = FontWeight.w800;

// Define the light and dark themes
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: primaryColor,
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: darkColor,
);

Color getBackgroundColor(bool isDarkMode) {
  return isDarkMode ? darkBackgroundColor : lightBackgroundColor;
}

Color getPrimaryColor(bool isDarkMode) {
  return isDarkMode ? darkColor : primaryColor;
}

Color getLightPrimaryColor(bool isDarkMode) {
  return isDarkMode ? darkColor : lightPrimary;
}

Color getWhiteColor(bool isDarkMode) {
  return isDarkMode ? darkColor : whiteColor;
}

Color getBlackColor(bool isDarkMode) {
  return isDarkMode ? whiteColor : darkColor;
}

TextStyle getBlackTextStyle(bool isDarkMode) {
  return isDarkMode ? whiteTextStyle : blackTextStyle;
}

TextStyle getPrimaryTextStyle(bool isDarkMode) {
  return isDarkMode ? whiteTextStyle : primaryTextStyle;
}

TextStyle getSecondaryTextStyle(bool isDarkMode) {
  return isDarkMode ? whiteTextStyle : secondaryTextStyle;
}
