// File: custom_card.dart
// A customizable card widget with an icon, title, optional subtitle, and trailing widget.
// Commonly used for dashboard or settings list items.

import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final IconData icon; // Icon displayed at the start of the card
  final String title; // Main text of the card
  final String? subtitle; // Optional secondary text
  final Widget? trailing; // Optional widget shown at the end of the card
  final VoidCallback? onTap; // Optional tap callback
  final EdgeInsetsGeometry? contentPadding; // Optional padding override
  final Widget? titleWidget; // Optional custom widget for the title section

  const CustomCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.contentPadding,
    this.titleWidget,
  });

  @override
  Widget build(BuildContext context) {
    // Builds a Material Card with ListTile layout, supporting optional customization
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.5)), // Rounded corners
      child: ListTile(
        contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 15, vertical: 2.5),
        leading: Icon(icon), // Display the icon on the left
        title: titleWidget ?? Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null ? Text(subtitle!) : null, // Optional subtitle
        trailing: trailing, // Optional trailing widget
        onTap: onTap, // Optional tap handler
      ),
    );
  }
}
