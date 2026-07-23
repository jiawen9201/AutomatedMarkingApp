// File: form_header_widget.dart
// A reusable widget for displaying an image, title, and optional subtitle as a header in authentication or form screens.

import 'package:flutter/material.dart';

class FormHeaderWidget extends StatelessWidget {
  const FormHeaderWidget(
      {super.key,
      this.imageColor,
      this.heightBetween,
      required this.image,
      required this.title,
      required this.subTitle,
      this.imageHeight = 0.2,
      this.crossAxisAlignment = CrossAxisAlignment.start,
      this.textAlign});

  final String image; // Asset path to the header image
  final String title; // Main title text
  final String? subTitle; // Optional subtitle text
  final Color? imageColor; // Optional tint color for the image
  final double imageHeight; // Image height as a fraction of screen height
  final double? heightBetween; // Custom vertical spacing between image and title
  final CrossAxisAlignment crossAxisAlignment; // Alignment of all content
  final TextAlign? textAlign; // Optional text alignment for subtitle

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Image(
          image: AssetImage(image),
          height: size.height * imageHeight,
        ),
        SizedBox(height: heightBetween),
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 10),
        if (subTitle != "")
          Text(subTitle!,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
