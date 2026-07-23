// File: sign_up_form.dart
// Widget containing the user registration form used on the sign-up screen.
// Includes full name, email, password, and confirm password fields with validation.
// Provides password visibility toggles and triggers user creation through SignUpController.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/constants/regex_patterns.dart';
import 'package:automark/src/features/authentication/controllers/signup_controller.dart';
import 'package:automark/src/features/authentication/models/user_model.dart';

class SignUpFormWidget extends StatefulWidget {
  const SignUpFormWidget({super.key});

  @override
  State<SignUpFormWidget> createState() => _SignUpFormWidgetState();
}

class _SignUpFormWidgetState extends State<SignUpFormWidget> {
  final controller = Get.find<SignUpController>(); // Gets the existing instance of SignUpController using GetX.
  final formKey = GlobalKey<FormState>(); // Key used to validate the form.
  final nameC = TextEditingController(); // Controller for full name input field.
  final emailC = TextEditingController(); // Controller for email input field.
  final passwordC = TextEditingController(); // Controller for password input field.
  final confirmPasswordC = TextEditingController(); // Controller for confirm password input field.
  // Observable booleans for toggling password visibility.
  final hidePassword = true.obs;
  final hideConfirmPassword = true.obs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full name input with basic empty-check validation.
            TextFormField(
              controller: nameC,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your full name';
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: fullName,
                hintText: fullName,
                prefixIcon: Icon(
                  Icons.person,
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 12.5),
              ),
            ),
            const SizedBox(height: 10),
            // Email input with format filtering and validation using regex.
            TextFormField(
              controller: emailC,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9@._%+-]")),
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
                labelText: email,
                hintText: email,
                prefixIcon: Icon(
                  Icons.email,
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 12.5),
              ),
            ),
            const SizedBox(height: 10),
            // Password input with length and match validation, toggle visibility button.
            Obx(() {
              return TextFormField(
                controller: passwordC,
                maxLength: 128,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp('[ ]')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password should be longer than 6 characters';
                  }
                  if (passwordC.text != confirmPasswordC.text) {
                    return 'Passwords do not match';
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
                      EdgeInsets.symmetric(horizontal: 10, vertical: 12.5),
                ),
              );
            }),
            const SizedBox(height: 10),
            // Confirm password input with matching validation and toggle visibility.
            Obx(() {
              return TextFormField(
                controller: confirmPasswordC,
                maxLength: 128,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp('[ ]')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter confirm password';
                  }
                  if (value.length < 6) {
                    return 'Password should be longer than 6 characters';
                  }
                  if (passwordC.text != confirmPasswordC.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
                obscureText: hideConfirmPassword.value,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: confirmPassword,
                  hintText: confirmPassword,
                  prefixIcon: Transform.rotate(
                      angle: 2.3562, child: const Icon(Icons.key)),
                  suffixIcon: IconButton(
                    onPressed: () => {
                      hideConfirmPassword.value = !hideConfirmPassword.value
                    },
                    icon: Icon(hideConfirmPassword.value
                        ? CupertinoIcons.eye_slash
                        : CupertinoIcons.eye),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 12.5),
                ),
              );
            }),
            const SizedBox(height: 20),
            // Validates the form and triggers user creation in SignUpController.
            // Shows a loading state and error snackbar if validation fails.
            LoadingButton(
              isLoading: controller.isLoading,
              text: signup.toUpperCase(),
              formKey: formKey, // Ensures form validation
              onValidationFailed: () => showCustomSnackbar("Sign-Up Form Error",
                  "Please provide your full name, email, password, and confirm your password.",
                  type: "error"),
              onPressed: () async {
                final user = UserModel(
                  fullName: nameC.text.trim(),
                  email: emailC.text,
                  password: passwordC.text,
                );
                await controller.createUser(user);
              },
            ),
          ],
        ),
      ),
    );
  }
}
