// File: theme.dart
// This file defines the global light and dark themes used in the application,
// referencing modular widget-level theme files for maintainability.

import 'package:automark/src/utils/theme/widget_themes/app_bar_theme.dart';
import 'package:flutter/material.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/utils/theme/widget_themes/elevated_button_theme.dart';
import 'package:automark/src/utils/theme/widget_themes/outlined_button_theme.dart';
import 'package:automark/src/utils/theme/widget_themes/text_field_theme.dart';
import 'package:automark/src/utils/theme/widget_themes/text_theme.dart';
import 'package:automark/src/utils/theme/widget_themes/bottom_navigation_bar_theme.dart';

class AppTheme {
  AppTheme._();

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.mainBlueColor),
    textTheme: TTextTheme.lightTextTheme,
    appBarTheme: TAppBarTheme.lightAppBarTheme,
    elevatedButtonTheme: TElevatedButtonTheme.lightElevatedButtonTheme,
    outlinedButtonTheme: TOutlinedButtonTheme.lightOutlinedButtonTheme,
    inputDecorationTheme: TextFormFieldTheme.lightInputDecorationTheme,
    bottomNavigationBarTheme:
        TBottomNavigationBarTheme.lightBottomNavigationBarTheme,
  );

  static ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.darkBlueColor,
      brightness: Brightness.dark,
    ),
    textTheme: TTextTheme.darkTextTheme,
    appBarTheme: TAppBarTheme.darkAppBarTheme,
    elevatedButtonTheme: TElevatedButtonTheme.darkElevatedButtonTheme,
    outlinedButtonTheme: TOutlinedButtonTheme.darkOutlinedButtonTheme,
    inputDecorationTheme: TextFormFieldTheme.darkInputDecorationTheme,
    bottomNavigationBarTheme:
        TBottomNavigationBarTheme.darkBottomNavigationBarTheme,
  );
}
