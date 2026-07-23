// File: outlined_button_theme.dart
// Defines theme styles for OutlinedButtons in both light and dark modes.

import 'package:flutter/material.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';

class TOutlinedButtonTheme {
  TOutlinedButtonTheme._();

  static final lightOutlinedButtonTheme =
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
          foregroundColor: Colors.black,
          backgroundColor: AppColors.mainGreyColor3,
          side:  const BorderSide(color: Colors.black),
          padding: const EdgeInsets.symmetric(vertical: buttonHeight),
        ),
      );
  
  static final darkOutlinedButtonTheme =
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
          foregroundColor: Colors.white,
          backgroundColor: AppColors.darkGreyColor2,
          side:  const BorderSide(color: Colors.white),
          padding: const EdgeInsets.symmetric(vertical: buttonHeight),
        ),
      );
}
