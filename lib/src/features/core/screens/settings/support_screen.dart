// File: support_screen.dart
// Displays support options including contact via email and downloading teacher guidelines.
// Includes custom cards for user interaction and uses overlays to indicate loading state.

import 'package:automark/src/common_widgets/card/custom_card.dart';
import 'package:automark/src/common_widgets/overlay/overlay_widget.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/common_widgets/form/form_header_widget.dart';
import 'package:automark/src/constants/image_strings.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final controller = Get.find<SettingsController>(); // Controller for handling support-related logic (e.g., guideline downloads)

  // Opens the default email app with prefilled subject and body
  void launchEmail(String email) async {
    Uri gmailUrl = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': "SubjectHere", 'body': "TellUsHere"},
    );

    if (await canLaunchUrl(gmailUrl)) {
      await launchUrl(gmailUrl);
    } else {
      throw 'Could not email ${gmailUrl.toString()}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Get.back(), // Navigates back to the previous screen
            icon: const Icon(CupertinoIcons.back),
          ),
          title: const Text(support),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
            child: Container(
          padding: const EdgeInsets.all(defaultSize),
          child: Column(
            children: [
              // App logo and description text
              const FormHeaderWidget(
                image: appLogoImage,
                title: supportScreenTitle,
                subTitle: supportScreenSubtitle,
                crossAxisAlignment: CrossAxisAlignment.center,
                heightBetween: 30.0,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: defaultSize),
              // Card for sending support email
              _buildSupportCard(
                icon: Icons.email,
                text: supportEmailAdress,
                onTap: () => launchEmail(supportEmailAdress),
              ),
              const SizedBox(height: 10),
              // Card for downloading the teacher guideline file
              _buildSupportCard(
                icon: Icons.file_present_rounded,
                text: guidelines,
                onTap: () async {
                  OverlayHelper.showOverlay(context);
                  await controller.downloadGuidelines();
                  OverlayHelper.removeOverlay();
                },
              ),
            ],
          ),
        )));
  }

  // Builds a custom card widget for support options
  Widget _buildSupportCard({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      icon: icon,
      title: text,
      onTap: onTap,
    );
  }
}
