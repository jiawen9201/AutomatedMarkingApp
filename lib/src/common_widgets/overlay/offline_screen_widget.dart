// File: offline_screen_widget.dart
// A simple UI widget that displays a message and icon when the user is offline.

import 'package:automark/src/constants/text_strings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(50), // Adds outer spacing
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start, // Aligns content to the top
        children: [
          const Icon(
            CupertinoIcons.wifi_slash, // Wi-Fi off icon
            size: 60,
          ),
          const SizedBox(height: 25), // Spacer between icon and text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5), // Horizontal padding around text
            child: Text(
              youAreOffline, // Message from constants
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
