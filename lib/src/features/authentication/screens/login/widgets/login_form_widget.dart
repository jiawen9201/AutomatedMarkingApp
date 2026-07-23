// File: login_form_widget.dart
// Widget that builds the login form with email and password fields.
// Includes field validation, password visibility toggle, "Forgot Password" button, and login submission.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/regex_patterns.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/authentication/controllers/login_controller.dart';
import 'package:automark/src/features/authentication/screens/login/forgot_password_screen.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final controller = Get.find<
      LoginController>(); // Retrieves the LoginController instance using GetX for login logic and state.
  final formKey =
      GlobalKey<FormState>(); // Key used to validate the login form fields.
  final emailC =
      TextEditingController(); // Controller for managing user input in the email field.
  final passwordC =
      TextEditingController(); // Controller for managing user input in the password field.
  final hidePassword = true
      .obs; // Observable boolean to toggle the visibility of the password field.

  @override
  Widget build(BuildContext context) {
    // Builds the login form UI including:
    // - Email input with validation
    // - Password input with visibility toggle and validation
    // - "Forgot Password" navigation button
    // - Login button with loading state and form validation
    return Form(
      key: formKey,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: emailC,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9@._%+-]")),
              ],
              // Validates the email input: must not be empty and must match a valid pattern.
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
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              return TextFormField(
                controller: passwordC,
                maxLength: 128,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp('[ ]')),
                ],
                // Validates the password input: must not be empty and must be at least 6 characters long.
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password should be longer than 6 characters';
                  }
                  return null;
                },
                obscureText: hidePassword.value,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: password,
                  hintText: password,
                  prefixIcon: Transform.rotate(
                      angle: 2.3562, child: const Icon(Icons.key)),
                  suffixIcon: IconButton(
                    onPressed: () => {hidePassword.value = !hidePassword.value},
                    icon: Icon(hidePassword.value
                        ? CupertinoIcons.eye_slash
                        : CupertinoIcons.eye),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                ),
              );
            }),
            const SizedBox(height: 5),
            // Forget password button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Get.off(
                    () => const ResetPasswordScreen(),
                    transition: Transition.rightToLeft,
                  );
                }, // Navigates to the password reset screen using a right-to-left transition.
                child: const Text(forgotPassword),
              ),
            ),

            LoadingButton(
              isLoading: controller.isLoading,
              text: login.toUpperCase(),
              formKey: formKey, // Pass the formKey to enable validation
              onValidationFailed: () => showCustomSnackbar("Login Form Error",
                  "Please enter your email and password to log in.",
                  type:
                      "error"), // Shows a custom error snackbar if form validation fails.
              onPressed: () async {
                await controller.loginUser(emailC.text, passwordC.text);
              }, // Calls the login method from the controller with entered email and password.
            ),
          ],
        ),
      ),
    );
  }
}
