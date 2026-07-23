// File: app_bar_theme.dart
// Defines light and dark themes for the AppBar used throughout the app.

import 'package:flutter/material.dart';
import 'package:automark/src/constants/colors.dart';

class TAppBarTheme {
  TAppBarTheme._();

  static AppBarTheme lightAppBarTheme = const AppBarTheme(
    backgroundColor: AppColors.mainBlueColor,
    iconTheme: IconThemeData(color: AppColors.whiteColor), // Icon color
    titleTextStyle: TextStyle(
        color: AppColors.whiteColor, fontSize: 20), // Title text color
    elevation: 2, // AppBar shadow effect
  );

  static AppBarTheme darkAppBarTheme = const AppBarTheme(
    backgroundColor: AppColors.darkBlueColor,
    iconTheme: IconThemeData(color: AppColors.whiteColor),
    titleTextStyle: TextStyle(color: AppColors.whiteColor, fontSize: 20),
    elevation: 2,
  );
}
