// File: settings_screen.dart
// Screen for app settings and preferences.
// Allows users to update account info, security settings, theme mode, and access support.
// Also includes a logout option with confirmation dialog.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/card/custom_card.dart';
import 'package:automark/src/common_widgets/card/red_action_card.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:automark/src/features/core/screens/settings/account_information_screen.dart';
import 'package:automark/src/features/core/screens/settings/account_security_screen.dart';
import 'package:automark/src/features/core/screens/settings/support_screen.dart';
import 'package:automark/src/services/theme/theme_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final controller = Get.put(SettingsController(), permanent: true); // Manage logout state
  final ThemeService _themeService = ThemeService(); // Handles theme switching
  String selectedTheme = 'system'; // Tracks selected theme mode

  @override
  void initState() {
    super.initState();
    // Initialize theme selection based on current app theme
    selectedTheme = _themeService.theme == ThemeMode.dark
        ? 'dark'
        : _themeService.theme == ThemeMode.light
            ? 'light'
            : 'system';
  }

  /// Updates theme mode and saves selection via ThemeService
  void _changeTheme(String? mode) {
    if (mode != null) {
      setState(() => selectedTheme = mode);
      _themeService.switchTheme(mode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(), // Go back to previous screen
          icon: const Icon(CupertinoIcons.back),
        ),
        title: const Text(settings),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultSize),
        child: Column(
          children: [
            // Navigate to Account Information screen
            _buildSettingCard(
              title: accountInformation,
              icon: Icons.account_circle,
              onTap: () {
                Get.to(
                  const AccountInformationScreen(),
                  transition: Transition.rightToLeft,
                );
              },
            ),
            const SizedBox(height: 10),
            // Theme mode selection (System / Light / Dark)
            _buildSettingCard(
              title: appearance,
              subtitle: selectThemeMode,
              icon: Icons.palette,
              child: DropdownButton<String>(
                value: selectedTheme,
                onChanged: _changeTheme,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'system', child: Text(systemDefault)),
                  DropdownMenuItem(value: 'light', child: Text(brightMode)),
                  DropdownMenuItem(value: 'dark', child: Text(darkMode)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Navigate to Account Security screen
            _buildSettingCard(
              title: accountSecurity,
              icon: Icons.security,
              onTap: () {
                Get.to(
                  const AccountSecurityScreen(),
                  transition: Transition.rightToLeft,
                );
              },
            ),
            const SizedBox(height: 10),
            // Navigate to Support screen
            _buildSettingCard(
              title: support,
              icon: Icons.support,
              onTap: () {
                Get.to(
                  const SupportScreen(),
                  transition: Transition.rightToLeft,
                );
              },
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            _buildLogoutCard(context),
          ],
        ),
      ),
    );
  }

  /// Builds a settings option card using CustomCard widget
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

  /// Builds the logout card at the bottom of settings screen
  Widget _buildLogoutCard(BuildContext context) {
    return RedActionCard(
      icon: Transform.rotate(
        angle: 3.1416,
        child: const Icon(Icons.logout, color: AppColors.whiteColor),
      ),
      text: logout,
      onTap: () => _showLogoutDialog(context),
    );
  }

  /// Shows confirmation dialog before logging out
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isLoading],
        child: CustomDialog(
          title: logout,
          iconWidget: Transform.rotate(
            angle: 3.1416,
            child: const Icon(
              Icons.logout,
              size: 80,
              color: AppColors.mainRedColor,
            ),
          ),
          content: logoutConfirm,
          actions: [
            // Logout button with loading state
            LoadingButton(
              isLoading: controller.isLoading,
              text: yes,
              expand: false,
              onPressed: () async {
                await controller.logout();
              },
            ),
            const SizedBox(height: 10),
            // Cancel button
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainRedColor,
                side: const BorderSide(color: AppColors.mainRedColor),
              ),
              child: const Text(no),
            ),
          ],
        ),
      ),
    );
  }
}
