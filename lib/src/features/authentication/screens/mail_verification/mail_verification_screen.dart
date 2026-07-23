// File: mail_verification_screen.dart
// This screen prompts the user to verify their email address after sign-up.
// It provides options to check verification status manually, resend the email,
// or go back to the welcome screen.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/controllers/mail_verification_controller.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';

class MailVerificationScreen extends StatelessWidget {
  const MailVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initializes and registers the MailVerificationController using GetX.
    // Manages email verification actions like resend and status check.
    final controller = Get.put(MailVerificationController());

    return Scaffold(
      body: Center(
          // Allows screen to scroll when keyboard is open or on small devices.
          child: SingleChildScrollView(
              // Provides full-width layout with consistent padding.
              child: Container(
                  width: double.infinity, // Ensures full width
                  padding: const EdgeInsets.all(defaultSize),
                  // Centers content both vertically and horizontally.
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(CupertinoIcons.envelope_badge,
                          size:
                              100), // Email icon for visual indication of verification.
                      const SizedBox(height: defaultSize),
                      Text(
                        emailVerificationTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ), // Title: "Verify Your Email" (from constants).
                      const SizedBox(height: 35),
                      Text(
                        emailVerificationSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ), // Subtitle: instruction text for verifying email.
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                            child: const Text(continueEmailVerification),
                            onPressed: () => controller
                                .manuallyCheckEmailVerificationStatus()), // Button to manually check if the email has been verified.
                      ),
                      const SizedBox(height: defaultSize),
                      TextButton(
                        onPressed: () async {
                          await controller.sendVerificationEmail();
                        },
                        child: const Text(resendEmailLink),
                      ), // Button to resend the verification email.
                      TextButton(
                          onPressed: () => AuthenticationRepository.instance
                              .backToWelcomePageFromMailVerification(),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(CupertinoIcons.arrow_left),
                              const SizedBox(width: 10),
                              Text(backToWelcomePage.toLowerCase()),
                            ],
                          )) // Button to return to the welcome page using a repository function.
                    ],
                  )))),
    );
  }
}
