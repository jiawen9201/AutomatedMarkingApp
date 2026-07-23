// File: overlay_widget.dart
// Displays a custom blocking overlay with a loading spinner and message, 
// useful for indicating download or loading operations without allowing user interaction.

import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:flutter/material.dart';

class OverlayHelper {
  static OverlayEntry? _overlayEntry;
  final String overlayText;

  OverlayHelper(this.overlayText);

  /// Shows a custom overlay with a loading spinner and message.
  static void showOverlay(BuildContext context,
      {String message = downloading}) {
    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          PositionedLoadingIndicator(message: message),
        ],
      ),
    );
    overlay.insert(_overlayEntry!);
  }

  /// Removes the currently active overlay, if any.
  static void removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

class PositionedLoadingIndicator extends StatelessWidget {
  final String message;
  final double left;
  final double right;
  final double top;
  final double bottom;

  const PositionedLoadingIndicator({
    super.key,
    required this.message,
    this.left = 0,
    this.right = 0,
    this.top = 0,
    this.bottom = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blocks taps outside the loading dialog
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {}, // Prevents dialog dismissal on background tap
          child: Container(
              color:
                  Colors.black.withValues(alpha: 0.5)), // Dimmed background
        ),

        // Centered loading indicator
        Positioned(
          left: left,
          right: right,
          top: top,
          bottom: bottom,
          child: Center(
            child: Card(
              elevation: 3, 
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(defaultSize),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      message,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
