// File: splash_screen.dart
// Initial screen shown when the app launches.
// Displays the app logo centered on a colored background while loading.

import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/image_strings.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors
          .mainBlueColor, // Sets the background color to match the app's main theme.
      // Displays the app logo centered on the screen.
      body: Center(
        child: Image.asset(
          appLogoImage,
          width: 150,
        ),
      ),
    );
  }
}
