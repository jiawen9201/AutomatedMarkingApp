// File: snackbar_widget.dart
// Utility for showing customized Snackbars using GetX, including support for success, error, and download-complete messages.

import 'dart:io';
import 'package:automark/src/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';

/// Displays a customizable Snackbar with different color schemes based on the [type].
/// 
/// Parameters:
/// - [title]: Title of the snackbar.
/// - [text]: Message content.
/// - [type]: Type of snackbar ('success', 'error', or 'default').
/// - [position]: Position of snackbar on screen (default is top).
/// - [duration]: Duration in seconds before snackbar disappears.
void showCustomSnackbar(String title, String text,
    {String type = "default",
    SnackPosition position = SnackPosition.TOP,
    int duration = 3}) {
  Get.closeCurrentSnackbar(); // Prevent multiple overlapping snackbars

  Color textColor;
  Color backgroundColor;

  // Choose colors based on type
  switch (type.toLowerCase()) {
    case "success":
      textColor = AppColors.mainGreenColor;
      backgroundColor = const Color.fromARGB(185, 159, 194, 147);
      break;
    case "error":
      textColor = AppColors.mainRedColor;
      backgroundColor = const Color.fromARGB(220, 194, 159, 147);
      break;
    default:
      textColor = AppColors.darkGreyColor1;
      backgroundColor = const Color.fromARGB(185, 194, 194, 194);
      break;
  }

  // Show the Snackbar with animation and custom style
  Get.snackbar(
    title,
    text,
    snackPosition: position,
    duration: Duration(seconds: duration),
    backgroundColor: backgroundColor,
    colorText: textColor,
    margin: const EdgeInsets.all(10),
    borderRadius: 8,
    isDismissible: true, // Allow dismissal
    snackStyle: SnackStyle.FLOATING,
    messageText: text.isEmpty
        ? Container()
        : Text(text, style: TextStyle(color: textColor)),
    onTap: (snackbar) {
      // No action on tap (snackbar stays visible)
    },
    animationDuration: const Duration(milliseconds: 300), // Smooth animation
  );
}

/// Displays a Snackbar when a file download completes, allowing user to tap or press a button to open it.
/// If the file no longer exists, an error Snackbar is shown.
void showDownloadSnackbar(String filePath, String fileName) {
  Get.closeCurrentSnackbar(); // Prevent stacking

  Get.snackbar(
    "Download Complete",
    "Tap to open: $fileName",
    backgroundColor: const Color.fromARGB(185, 147, 159, 194),
    colorText: AppColors.mainBlueColor,
    snackPosition: SnackPosition.TOP,
    duration: const Duration(seconds: 5),
    isDismissible: true, 
    animationDuration: const Duration(milliseconds: 300), 
    onTap: (snackbar) async {
      if (await File(filePath).exists()) {
        OpenFile.open(filePath); // Open file on tap
      } else {
        showCustomSnackbar(
            "File Not Found", "The file has been deleted or moved.",
            type: "error");
      }
    },
    mainButton: TextButton(
      onPressed: () async {
        if (await File(filePath).exists()) {
          OpenFile.open(filePath); // Open file on button click
        } else {
          showCustomSnackbar(
              "File Not Found", "The file has been deleted or moved.",
              type: "error");
        }
      },
      child: const Text(
        "OPEN",
        style: TextStyle(
            color: AppColors.mainBlueColor, fontWeight: FontWeight.bold),
      ),
    ),
  );
}
