// File: login_footer_widget.dart
// Widget displaying the footer section of the login screen.
// Includes Google SSO button and a link to the sign-up screen.

import 'package:automark/src/common_widgets/button/loading_google_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/controllers/login_controller.dart';
import 'package:automark/src/features/authentication/screens/signup/signup_screen.dart';

class LoginFooterWidget extends StatefulWidget {
  const LoginFooterWidget({super.key});

  @override
  State<LoginFooterWidget> createState() => _LoginFooterWidgetState();
}

class _LoginFooterWidgetState extends State<LoginFooterWidget> {
  // Retrieves the LoginController instance using GetX for authentication actions.
  final controller = Get.find<LoginController>();

  @override
  Widget build(BuildContext context) {
    // Builds the footer UI with a Google sign-in button and sign-up navigation link.
    return Column(
      children: [
        const Text("OR"),
        const SizedBox(
          height: 12.5,
        ),
        LoadingOutlinedGoogleButton(
          isLoading: controller.isLoadingGoogleSSO,
          onPressed: () async {
            await controller.googleSignIn();
          },
        ),
        const SizedBox(
          height: 5,
        ),
        TextButton(
          onPressed: () {
            Get.off(
              () => const SignUpScreen(),
              transition: Transition.rightToLeft,
            );
          },
          child: Text.rich(TextSpan(children: [
            TextSpan(
              text: dontHaveAnAccount,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            TextSpan(
                text: signup.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ])),
        ),
      ],
    );
  }
}
