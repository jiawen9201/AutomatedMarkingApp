// File: centered_text_card.dart
// A reusable card widget that displays a single line of centered text with themed styling.

import 'package:flutter/material.dart';

class CenteredTextCard extends StatelessWidget {
  final String text; // The text to display at the center of the card

  const CenteredTextCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
     // Builds a card with centered text using the current theme's secondary color scheme
    return Card(
      color: Theme.of(context).colorScheme.secondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.5), // Rounded corners
      ),
      child: ListTile(
        title: Text(
          text,
          textAlign: TextAlign.center, // Center-align the text
          style: TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSecondary,
          ),
        ),
      ),
    );
  }
}
