// File: custom_dialog.dart
// A customizable animated dialog widget with optional icon, text or widget content, and a flexible list of actions.

import 'package:flutter/material.dart';

class CustomDialog extends StatefulWidget {
  final String title; // Title text displayed at the top of the dialog
  final Widget? iconWidget; // Optional icon displayed below the title
  final String? content; // Optional text content (used if contentWidget is null)
  final Widget? contentWidget; // Optional custom widget content
  final List<Widget> actions; // List of widgets to display as dialog actions

  const CustomDialog({
    super.key,
    required this.title,
    this.iconWidget,
    this.content,
    this.contentWidget,
    required this.actions,
  });

  @override
  CustomDialogState createState() => CustomDialogState();
}

class CustomDialogState extends State<CustomDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController; // Controls the scale animation
  late Animation<double> _scaleAnimation; // Animation applied to the dialog

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), // Duration of the animation
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack, // Smooth and bouncy curve
    );
    _animationController.forward(); // Start the animation
  }

  @override
  void dispose() {
    _animationController.dispose(); // Clean up the controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Builds the animated dialog with title, optional icon, content, and actions
    return ScaleTransition(
      scale: _scaleAnimation,
      child: AlertDialog(
        title: Column(
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.iconWidget != null) ...[
              const SizedBox(height: 10),
              widget.iconWidget!,
            ],
          ],
        ),
        content: widget.contentWidget ??
            (widget.content != null
                ? Text(widget.content!, textAlign: TextAlign.center)
                : null), // Use either widget content or fallback to text
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.actions, // Custom list of dialog buttons or widgets
          ),
        ],
      ),
    );
  }
}
