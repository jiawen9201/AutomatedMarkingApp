// File: loading_google_button.dart
// A reusable outlined button for signing in with Google, displaying a loading spinner during processing.

import 'package:automark/src/constants/image_strings.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoadingOutlinedGoogleButton extends StatelessWidget {
  final RxBool isLoading; // Observable loading state to toggle between spinner and icon
  final VoidCallback onPressed; // Action to perform when button is pressed

  const LoadingOutlinedGoogleButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Reactively updates UI based on loading state
    return Obx(
      () => SizedBox(
        width: double.infinity, // Full-width button
        child: OutlinedButton.icon(
          // Show spinner or Google icon depending on `isLoading`
          icon: isLoading.value
              ? const SizedBox(
                  width: 20.0,
                  height: 20.0,
                  child: CircularProgressIndicator(strokeWidth: 2.0),
                )
              : const Image(
                  image: AssetImage(googleLogoImage),
                  width: 20.0,
                ),
          onPressed: isLoading.value ? null : onPressed, // Disable if loading
          label: const Text(signInWithGoogle), // Label for the button
        ),
      ),
    );
  }
}
