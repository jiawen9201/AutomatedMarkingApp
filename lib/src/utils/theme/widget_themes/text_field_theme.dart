// File: text_field_theme.dart
// Defines input decoration themes for TextFormField widgets in both light and dark modes.

import 'package:flutter/material.dart';
import 'package:automark/src/constants/colors.dart';

class TextFormFieldTheme {
  TextFormFieldTheme._();

  static InputDecorationTheme lightInputDecorationTheme = InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
    prefixIconColor: AppColors.mainBlueColor,
    floatingLabelStyle: const TextStyle(color: AppColors.mainBlueColor),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(width: 2, color: AppColors.mainBlueColor),
    ),
    contentPadding:
        const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
  );

  static InputDecorationTheme darkInputDecorationTheme = InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
    prefixIconColor: AppColors.mainGreyColor3,
    floatingLabelStyle: const TextStyle(color: AppColors.mainGreyColor3),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(width: 2, color: AppColors.mainGreyColor3),
    ),
    contentPadding:
        const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
  );
}
