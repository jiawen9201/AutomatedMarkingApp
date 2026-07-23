// File: elevated_button_theme.dart
// Defines custom styles for ElevatedButtons in light and dark themes.

import 'package:flutter/material.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';

class TElevatedButtonTheme {
  TElevatedButtonTheme._();

  static final lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      foregroundColor: Colors.white,
      backgroundColor: AppColors.mainBlueColor,
      side: const BorderSide(color: AppColors.mainBlueColor),
      padding: const EdgeInsets.symmetric(vertical: buttonHeight),
    ),
  );

  static final darkElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      foregroundColor: Colors.white,
      backgroundColor: AppColors.darkBlueColor,
      side: const BorderSide(color: AppColors.darkBlueColor),
      padding: const EdgeInsets.symmetric(vertical: buttonHeight),
    ),
  );
}
