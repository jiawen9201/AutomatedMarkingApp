// File: change_email_screen.dart
// Screen for changing user email in email/password accounts.
// Includes validation, password reauthentication, and SSO conversion handling.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/regex_patterns.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';

class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final controller = Get.find<SettingsController>();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final hidePassword = true.obs;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // Builds the change email form or warning UI based on account type (SSO or email/password).
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: LoadingWrapperWidget(
        loadingStates: [controller.isLoadingChangeEmail],
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(CupertinoIcons.back),
            ),
            title: const Text(changeEmail),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(defaultSize),
            child: !controller.authRepo.isEmailPasswordUser()
                ? _buildSSOWarningUI() // Show warning if user uses SSO
                : Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Email input field with format and duplication validation
                        TextFormField(
                          controller: emailC,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r"[a-zA-Z0-9@._%+-]")),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter new email';
                            }
                            if (!RegExp(emailPattern).hasMatch(value)) {
                              return 'Enter a valid email address';
                            }
                            if (value ==
                                FirebaseAuth.instance.currentUser!.email) {
                              return 'New email is the same as current email.';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.email),
                            labelText: newEmail,
                            hintText: newEmail,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 15),
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        // Password input field with visibility toggle
                        Obx(() {
                          return TextFormField(
                            controller: passwordC,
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
                            obscureText: hidePassword.value,
                            decoration: InputDecoration(
                              counterText: '',
                              labelText: currentPassword,
                              hintText: currentPassword,
                              prefixIcon: Transform.rotate(
                                  angle: 2.3562, child: const Icon(Icons.key)),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    {hidePassword.value = !hidePassword.value},
                                icon: Icon(hidePassword.value
                                    ? CupertinoIcons.eye_slash
                                    : CupertinoIcons.eye),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 15),
                            ),
                          );
                        }),
                        const SizedBox(height: 20),
                        // Submit button to validate and initiate email change
                        LoadingButton(
                          isLoading: controller.isLoadingChangeEmail,
                          text: changeEmail,
                          formKey: formKey,
                          onValidationFailed: () => showCustomSnackbar(
                            "Change Email Form Error",
                            "Please enter your new email and current password correctly.",
                            type: "error",
                          ),
                          onPressed: () async {
                            await controller.changeEmail(
                                emailC.text, passwordC.text);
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

  // Builds warning UI for SSO users who cannot change their email directly.
  Widget _buildSSOWarningUI() {
    return Column(
      children: [
        const Icon(Icons.mail_lock_outlined, size: 80),
        const SizedBox(height: defaultSize),
        const Text(
          emailChangeDisabled,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: defaultSize),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              _showConvertDialog();
            },
            child: const Text(addEmailPasswordLogin),
          ),
        ),
      ],
    );
  }

  // Shows dialog to allow SSO users to convert their account to email/password.
  void _showConvertDialog() {
    final formKey = GlobalKey<FormState>();
    final passwordC = TextEditingController();
    final confirmPasswordC = TextEditingController();
    final hidePassword = true.obs;
    final hideConfirmPassword = true.obs;

    showDialog(
      context: Get.context!,
      builder: (context) => GestureDetector(
        onTap: () =>
            FocusScope.of(context).unfocus(), // Dismiss keyboard on tap
        child: LoadingWrapperWidget(
          loadingStates: [controller.isLoadingChangeEmail],
          child: CustomDialog(
            title: addEmailPasswordLogin,
            contentWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  addEmailPasswordLoginSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      // Password input field with validation and toggle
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
                              onPressed: () =>
                                  hidePassword.value = !hidePassword.value,
                              icon: Icon(hidePassword.value
                                  ? CupertinoIcons.eye_slash
                                  : CupertinoIcons.eye),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 15),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      // Confirm password field with validation and toggle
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
                              onPressed: () => hideConfirmPassword.value =
                                  !hideConfirmPassword.value,
                              icon: Icon(hideConfirmPassword.value
                                  ? CupertinoIcons.eye_slash
                                  : CupertinoIcons.eye),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 15),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  // Cancel button to dismiss dialog
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainRedColor,
                        side: const BorderSide(color: AppColors.mainRedColor),
                      ),
                      child: const Text(cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Confirm button to trigger SSO conversion
                  Expanded(
                    child: LoadingButton(
                      isLoading: controller.isLoadingChangeEmail,
                      text: confirm,
                      expand: false,
                      formKey: formKey,
                      onValidationFailed: () => showCustomSnackbar(
                        "Add Email/Password Login Form Error",
                        "Please enter a valid password and confirm your password correctly.",
                        type: "error",
                      ),
                      onPressed: () async {
                        await controller.convertSSOToEmail(passwordC.text);
                      },
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
