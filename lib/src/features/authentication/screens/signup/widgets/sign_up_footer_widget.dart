// File: sign_up_footer.dart
// Widget that displays the footer of the sign-up screen.
// Includes Google Sign-In button and a button to navigate to the login screen.
// Uses GetX for controller access and navigation.

import 'package:automark/src/common_widgets/button/loading_google_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/controllers/login_controller.dart';
import 'package:automark/src/features/authentication/screens/login/login_screen.dart';

class SignUpFooterWidget extends StatefulWidget {
  const SignUpFooterWidget({
    super.key,
  });

  @override
  State<SignUpFooterWidget> createState() => _SignUpFooterWidgetState();
}

class _SignUpFooterWidgetState extends State<SignUpFooterWidget> {
  final controller = Get.find<LoginController>(); // Accesses the existing instance of LoginController via GetX.

  @override
  Widget build(BuildContext context) {
    // Builds the vertical layout for footer elements.
    return Column(children: [
      const Text("OR"), // Separator text between form and social login option.
      const SizedBox(
        height: 12.5,
      ),
      // Button to trigger Google Sign-In with loading state.
      LoadingOutlinedGoogleButton(
        isLoading: controller.isLoadingGoogleSSO, // Displays a loading spinner if the Google Sign-In process is ongoing.
        onPressed: () async {
          await controller.googleSignIn();
        }, // Initiates the Google Sign-In process when tapped.
      ),
      const SizedBox(
        height: 5,
      ),
      // Button that navigates to the Login screen if the user already has an account.
      TextButton(
        onPressed: () {
          Get.off(
            () => const LoginScreen(),
            transition: Transition.rightToLeft,
          ); // Navigates to LoginScreen and removes the current screen from the navigation stack.
        },
        child: Text.rich(TextSpan(children: [
          TextSpan(
            text: alreadyHaveAnAccount,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          TextSpan(
              text: login.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ])),
      ),
    ]);
  }
}
