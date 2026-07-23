// File: login_screen.dart
// The main login screen that assembles the header, login form, and footer.
// Uses GetX for controller binding and state management.
// Displays loading overlay when logging in or using Google sign-in.

import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/features/authentication/controllers/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:automark/src/common_widgets/form/form_header_widget.dart';
import 'package:automark/src/constants/image_strings.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/screens/login/widgets/login_footer_widget.dart';
import 'package:automark/src/features/authentication/screens/login/widgets/login_form_widget.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final controller = Get.put(LoginController()); // Instantiates and registers the LoginController using GetX for state handling.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
          onTap: () =>
              FocusScope.of(context).unfocus(), // Dismisses the keyboard when the user taps outside a text field.
          child: LoadingWrapperWidget(
            loadingStates: [controller.isLoading, controller.isLoadingGoogleSSO], // Shows a loading overlay when login or Google SSO is in progress.
            child: Center(
              child: SingleChildScrollView(
                // Makes the login screen scrollable, especially useful on smaller screens.
                child: Container(
                  width: double.infinity, // Ensures full width
                  padding: const EdgeInsets.all(defaultSize),
                  // Adds consistent padding and ensures the layout takes full width.
                  child: const Column(
                    // Vertically stacks the form header, login form, and footer.
                    mainAxisAlignment:
                        MainAxisAlignment.center, // Center vertically
                    crossAxisAlignment:
                        CrossAxisAlignment.center, // Center horizontally
                    children: [
                      FormHeaderWidget(
                        image: appLogoImage,
                        title: loginScreenTitle,
                        subTitle: "",
                        crossAxisAlignment: CrossAxisAlignment.center,
                        heightBetween: 30.0,
                        textAlign: TextAlign.center,
                      ), // Displays the app logo and login title at the top of the screen.
                      LoginForm(), // Custom widget that contains the login fields and logic.
                      LoginFooterWidget(), // Contains "OR", Google sign-in button, and sign-up navigation.
                    ],
                  ),
                ),
              ),
            ),
          )),
    );
  }
}
