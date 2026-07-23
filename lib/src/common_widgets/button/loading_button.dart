// File: loading_button.dart
// A reusable button widget that shows a loading spinner while processing an action. 
// Supports optional form validation, icon, custom background color, and validation failure handling.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoadingButton extends StatelessWidget {
  final RxBool isLoading; // Observable boolean to control loading state
  final String text; // Text displayed on the button
  final VoidCallback onPressed; // Callback function when button is pressed
  final GlobalKey<FormState>? formKey; // Optional form key for validation
  final Color? backgroundColor; // Optional background color for the button
  final IconData? icon; // Optional icon to show before the text
  final bool expand; // Whether the button should expand to full width
  final Function()? onValidationFailed; // Optional callback if form validation fails

  const LoadingButton({
    super.key,
    required this.isLoading,
    required this.text,
    required this.onPressed,
    this.formKey,
    this.backgroundColor,
    this.icon,
    this.expand = true, // Default to stretching the button
    this.onValidationFailed,
  });

  @override
  Widget build(BuildContext context) {
    // Reactive UI that listens to `isLoading` and updates accordingly
    return Obx(
      () => SizedBox(
        width:
            expand ? double.infinity : null, // Expand based on `expand` flag
        child: ElevatedButton(
          onPressed: isLoading.value
              ? null
              : () {
                  // Validate form if formKey is provided
                  if (formKey != null) {
                    if (!formKey!.currentState!.validate()) {
                      onValidationFailed?.call(); // Trigger custom validation fail handler
                      return;
                    }
                  }
                  onPressed(); // Proceed with normal action
                },
          style: backgroundColor != null
              ? ElevatedButton.styleFrom(backgroundColor: backgroundColor)
              : null, // Apply custom background color if provided
          // Display loading spinner or button content
          child: isLoading.value
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon), // Show icon if provided
                      const SizedBox(width: 8),
                    ],
                    Text(text), // Show button label
                  ],
                ),
        ),
      ),
    );
  }
}
