// File: forgot_password_screen.dart
// Screen that allows users to request a password reset via email.
// Includes form validation and sends the request through LoginController.
// Uses GetX for navigation and loading state handling.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:automark/src/features/authentication/screens/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/constants/regex_patterns.dart';
import 'package:automark/src/features/authentication/controllers/login_controller.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ResetPasswordScreenState createState() => ResetPasswordScreenState();
}

class ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final controller = Get.put(
      LoginController()); // Instantiates and registers the LoginController using GetX.
  final formKey =
      GlobalKey<FormState>(); // Key used to validate the password reset form.
  final emailC =
      TextEditingController(); // Controller for the email input field.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
          onTap: () => FocusScope.of(context)
              .unfocus(), // Dismisses the keyboard when tapping outside text fields.
          child: LoadingWrapperWidget(
            loadingStates: [
              controller.isLoading
            ], // Displays a loading overlay when the reset request is in progress.
            child: Center(
              child: SingleChildScrollView(
                // Allows the layout to be scrollable, especially on smaller screens.
                child: Container(
                    width: double.infinity, // Ensures full width
                    padding: const EdgeInsets.all(defaultSize),
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center, // Center vertically
                      crossAxisAlignment:
                          CrossAxisAlignment.center, // Center horizontally
                      children: [
                        const Icon(CupertinoIcons.question_circle,
                            size:
                                90), // Large icon for visual indication of a help/reset context.
                        const SizedBox(height: 15),
                        Text(
                          forgotPasswordTitle,
                          style: Theme.of(context).textTheme.headlineLarge,
                          textAlign: TextAlign.center,
                        ), // Title text for the password reset screen.
                        const SizedBox(height: 15),
                        Text(
                          emailVerification,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ), // Subtitle explaining the reset password process.
                        const SizedBox(height: 20),
                        Form(
                          key:
                              formKey, // Wraps the form fields to enable validation.
                          child: Column(children: [
                            TextFormField(
                              // Email input field with regex-based validation.
                              readOnly: controller.isLoading.value,
                              controller: emailC,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r"[a-zA-Z0-9@._%+-]")),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(emailPattern).hasMatch(value)) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.email),
                                labelText: email,
                                hintText: email,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 15),
                              ),
                            ),
                            const SizedBox(height: 20),
                            LoadingButton(
                              // Submit button that validates the form and sends the reset request.
                              isLoading: controller.isLoading,
                              text: sendRequest,
                              formKey:
                                  formKey, // Ensures form validation before calling the function
                              onPressed: () async {
                                await controller.resetPassword(
                                    emailC.text, context);
                              },
                            ),
                            const SizedBox(height: 25),
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                  // Navigates back to the Login screen on tap.
                                  onPressed: () {
                                    Get.off(
                                      () => const LoginScreen(),
                                      transition: Transition.rightToLeft,
                                    ); // Navigates to LoginScreen and removes current screen from the navigation stack.
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(CupertinoIcons.arrow_left),
                                      const SizedBox(width: 10),
                                      Text(backToLogin.toLowerCase()),
                                    ],
                                  )),
                            ),
                          ]),
                        ),
                      ],
                    )),
              ),
            ),
          )),
    );
  }
}
