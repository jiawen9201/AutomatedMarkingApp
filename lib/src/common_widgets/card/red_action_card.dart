// File: red_action_card.dart
// A red-colored card widget with a centered icon and text row, typically used for delete or warning actions.

import 'package:automark/src/constants/colors.dart';
import 'package:flutter/material.dart';

class RedActionCard extends StatelessWidget {
  final Widget icon; // Widget icon to display before the text
  final String text; // Label text shown on the card
  final VoidCallback onTap; // Callback function when the card is tapped

  const RedActionCard({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Builds a red action card with rounded corners and centered content
    return Card(
      elevation: 2,
      color: AppColors.mainRedColor, // Uses custom red color from theme
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.5)), // Rounded edges
      child: ListTile(
        onTap: onTap, // Executes action when tapped
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center, // Center icon and text
          children: [
            icon, // Icon or image passed as a widget
            const SizedBox(width: 10), // Space between icon and text
            Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.whiteColor, // White text for contrast
              ),
            ),
          ],
        ),
      ),
    );
  }
}
