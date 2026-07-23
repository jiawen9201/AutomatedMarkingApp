// File: account_security_screen.dart
// Screen for managing user account security settings.
// Allows users to change their email, change their password, or delete their account.
// Includes reauthentication flow for sensitive actions like account deletion.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/card/custom_card.dart';
import 'package:automark/src/common_widgets/card/red_action_card.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:automark/src/features/core/screens/settings/change_email_screen.dart';
import 'package:automark/src/features/core/screens/settings/change_password_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final controller = Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Builds the main account security screen layout with options to change email, password, or delete account.
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(CupertinoIcons.back),
        ),
        title: const Text(accountSecurity),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultSize),
        child: Column(
          children: [
            _buildSettingCard(
              title: changeEmail,
              icon: Icons.email,
              onTap: () {
                Get.to(
                  const ChangeEmailScreen(),
                  transition: Transition.rightToLeft,
                );
              },
            ),
            const SizedBox(height: 10),
            _buildSettingCard(
              title: changePassword,
              icon: Icons.lock,
              onTap: () {
                Get.to(
                  const ChangePasswordScreen(),
                  transition: Transition.rightToLeft,
                );
              },
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            _buildDeleteAccountCard(context),
          ],
        ),
      ),
    );
  }

  // Builds a setting card with title, icon, and optional subtitle or trailing widget.
  // Used for navigation to change email or password screens.
  Widget _buildSettingCard({
    required String title,
    String? subtitle,
    required IconData icon,
    VoidCallback? onTap,
    Widget? child,
  }) {
    return CustomCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing:
          child ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
    );
  }

  // Builds the red-colored delete account card shown at the bottom of the screen.
  Widget _buildDeleteAccountCard(BuildContext context) {
    return RedActionCard(
      icon: const Icon(Icons.delete, color: AppColors.whiteColor),
      text: deleteAccount,
      onTap: () => _showDeleteAccountDialog(context),
    );
  }

  // Shows a confirmation dialog before attempting to delete the user account.
  // Wrapped in a loading overlay and triggers reauthentication.
  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isLoading],
        child: CustomDialog(
          title: deleteAccount,
          iconWidget: const Icon(
            Icons.delete_forever,
            size: 80,
            color: AppColors.mainRedColor,
          ),
          content: deleteAccountConfirm,
          actions: [
            LoadingButton(
              isLoading: controller.isLoading,
              text: delete,
              expand: false,
              onPressed: () async {
                await controller.deleteUserAccount(
                    context: context, askUserForPassword: _askUserForPassword);
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainRedColor,
                side: const BorderSide(color: AppColors.mainRedColor),
              ),
              child: const Text(cancel),
            ),
          ],
        ),
      ),
    );
  }

  // Prompts the user to re-enter their password using a custom dialog form.
  // Validates password input and returns the entered password for reauthentication.
  Future<String?> _askUserForPassword() async {
    final passwordController = TextEditingController();
    final hidePassword = true.obs;
    final formKey = GlobalKey<FormState>();
    String? enteredPassword;

    await showDialog(
      context: Get.context!,
      builder: (context) => GestureDetector(
        onTap: () =>
            FocusScope.of(context).unfocus(), // Dismiss keyboard on tap
        child: CustomDialog(
          title: reauthentication,
          contentWidget: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Please enter your password to continue.",
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Obx(() {
                  return TextFormField(
                    controller: passwordController,
                    maxLength: 128,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password should be at least 6 characters';
                      }
                      return null;
                    },
                    obscureText: hidePassword.value,
                    decoration: InputDecoration(
                      counterText: '',
                      labelText: "Password",
                      hintText: "Password",
                      prefixIcon: Transform.rotate(
                        angle: 2.3562,
                        child: const Icon(Icons.key),
                      ),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            hidePassword.value = !hidePassword.value,
                        icon: Icon(hidePassword.value
                            ? CupertinoIcons.eye_slash
                            : CupertinoIcons.eye),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  enteredPassword = passwordController.text;
                  Navigator.of(Get.context!).pop();
                } else {
                  showCustomSnackbar(
                    "Reauthentication Form Error",
                    "Please enter your current password correctly to proceed.",
                    type: "error",
                  );
                }
              },
              child: const Text(confirm),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.of(Get.context!).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainRedColor,
                side: const BorderSide(color: AppColors.mainRedColor),
              ),
              child: const Text("Cancel"),
            ),
          ],
        ),
      ),
    );

    return enteredPassword;
  }
}
