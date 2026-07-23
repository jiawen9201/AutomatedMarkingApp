// File: bottom_navigation_bar_theme.dart
// Defines light and dark theme settings for BottomNavigationBar.

import 'package:flutter/material.dart';
import 'package:automark/src/constants/colors.dart';

class TBottomNavigationBarTheme {
  TBottomNavigationBarTheme._();

  static BottomNavigationBarThemeData lightBottomNavigationBarTheme =
      const BottomNavigationBarThemeData(
    backgroundColor: AppColors.mainBlueColor,
    selectedItemColor: AppColors.whiteColor,
    unselectedItemColor: Colors.transparent,
    showSelectedLabels: true,
    showUnselectedLabels: false,
  );

  static BottomNavigationBarThemeData darkBottomNavigationBarTheme =
      const BottomNavigationBarThemeData(
    backgroundColor: AppColors.darkBlueColor,
    selectedItemColor: AppColors.whiteColor,
    unselectedItemColor: Colors.transparent,
    showSelectedLabels: true,
    showUnselectedLabels: false,
  );
}
