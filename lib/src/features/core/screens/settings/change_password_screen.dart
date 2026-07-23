// Filename: change_password_screen.dart
// Description: Provides the UI and logic for email/password users to securely change their account password.
// Users signed in via Google SSO are shown a warning that this feature is unavailable to them.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final controller = Get.find<SettingsController>(); // Controller that handles password change logic
  final formKey = GlobalKey<FormState>(); // Key used to validate the form
  // Controllers for each password input field
  final currentPasswordC = TextEditingController();
  final newPasswordC = TextEditingController();
  final confirmPasswordC = TextEditingController();
  // Observables to toggle password visibility
  final hideCurrentPassword = true.obs;
  final hideNewPassword = true.obs;
  final hideConfirmPassword = true.obs;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: LoadingWrapperWidget(
        loadingStates: [controller.isLoadingChangePassword],
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Get.back(), // Navigates back to the previous screen
              icon: const Icon(CupertinoIcons.back),
            ),
            title: const Text(changePassword),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(defaultSize),
            child: !controller.authRepo.isEmailPasswordUser()
                ? _buildSSOWarningUI() // Display warning UI if user is SSO
                : Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Input field for current password
                        Obx(() {
                          return TextFormField(
                            controller: currentPasswordC,
                            maxLength: 128,
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(RegExp('[ ]')),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter current password';
                              }
                              if (value.length < 6) {
                                return 'Password should be longer than 6 characters';
                              }
                              return null;
                            },
                            obscureText: hideCurrentPassword.value,
                            decoration: InputDecoration(
                              counterText: '',
                              labelText: currentPassword,
                              hintText: currentPassword,
                              prefixIcon: Transform.rotate(
                                  angle: 2.3562, child: const Icon(Icons.key)),
                              suffixIcon: IconButton(
                                onPressed: () => {
                                  hideCurrentPassword.value =
                                      !hideCurrentPassword.value
                                },
                                icon: Icon(hideCurrentPassword.value
                                    ? CupertinoIcons.eye_slash
                                    : CupertinoIcons.eye),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 15),
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        // Input field for new password
                        Obx(() {
                          return TextFormField(
                            controller: newPasswordC,
                            maxLength: 128,
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(RegExp('[ ]')),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter new password';
                              }
                              if (value.length < 6) {
                                return 'Password should be longer than 6 characters';
                              }
                              if (newPasswordC.text != confirmPasswordC.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                            obscureText: hideNewPassword.value,
                            decoration: InputDecoration(
                              counterText: '',
                              labelText: newPassword,
                              hintText: newPassword,
                              prefixIcon: Transform.rotate(
                                  angle: 2.3562, child: const Icon(Icons.key)),
                              suffixIcon: IconButton(
                                onPressed: () => {
                                  hideNewPassword.value = !hideNewPassword.value
                                },
                                icon: Icon(hideNewPassword.value
                                    ? CupertinoIcons.eye_slash
                                    : CupertinoIcons.eye),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 15),
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        // Input field to confirm new password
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
                              if (newPasswordC.text != confirmPasswordC.text) {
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
                                  hideConfirmPassword.value =
                                      !hideConfirmPassword.value
                                },
                                icon: Icon(hideConfirmPassword.value
                                    ? CupertinoIcons.eye_slash
                                    : CupertinoIcons.eye),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 15),
                            ),
                          );
                        }),
                        const SizedBox(height: 20),
                        // Button to submit password change request
                        LoadingButton(
                          isLoading: controller.isLoadingChangePassword,
                          text: changePassword,
                          formKey: formKey,
                          onValidationFailed: () => showCustomSnackbar(
                            "Change Password Form Error",
                            "Please enter your current password, new password, and confirm your new password correctly.",
                            type: "error",
                          ),
                          onPressed: () async {
                            await controller.changePassword(
                                currentPasswordC.text, newPasswordC.text);
                          },
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  // UI shown for users signed in with Google SSO, indicating password change is not available
  Widget _buildSSOWarningUI() {
    return const Column(
      children: [
        Icon(Icons.lock_outline, size: 80),
        SizedBox(height: defaultSize),
        Text(
          passwordChangeDisabled,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
