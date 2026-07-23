// File: signup_screen.dart
// UI screen for user registration, containing the full sign-up form and footer.
// Wraps content with loading overlay and handles Google sign-in loading state.
// Initializes both login and sign-up controllers using GetX.

import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/features/authentication/controllers/login_controller.dart';
import 'package:automark/src/features/authentication/controllers/signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:automark/src/common_widgets/form/form_header_widget.dart';
import 'package:automark/src/constants/image_strings.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/screens/signup/widgets/sign_up_footer_widget.dart';
import 'package:automark/src/features/authentication/screens/signup/widgets/sign_up_form_widget.dart';
import 'package:get/get.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final controllerLogin = Get.put(LoginController()); // Instantiates and registers LoginController (used for Google sign-in).
  final controllerSignUp = Get.put(SignUpController()); // Instantiates and registers SignUpController (used for sign-up logic).

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () =>
            FocusScope.of(context).unfocus(), // Taps outside input will dismiss the keyboard.
        child: LoadingWrapperWidget(
          loadingStates: [controllerSignUp.isLoading, controllerLogin.isLoadingGoogleSSO], // Shows loading overlay when sign-up or Google sign-in is in progress.
          child: Center(
            child: SingleChildScrollView(
              // Enables scrolling when keyboard is open.
              child: Container(
                width: double.infinity, // Ensure full width
                padding: const EdgeInsets.all(defaultSize),
                // Provides consistent padding and full-width layout.
                child: const Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  crossAxisAlignment:
                      CrossAxisAlignment.center,
                  // Centers all elements on screen vertically and horizontally.
                  children: [
                    // Displays the app logo and title for the sign-up screen.
                    FormHeaderWidget(
                      image: appLogoImage,
                      title: signUpScreenTitle,
                      subTitle: "",
                      crossAxisAlignment: CrossAxisAlignment.center,
                      heightBetween: 30.0,
                      textAlign: TextAlign.center,
                    ),
                    SignUpFormWidget(), // Form fields and validation for user registration.
                    SignUpFooterWidget(), // Footer with navigation prompt or terms (e.g., already have an account).
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
