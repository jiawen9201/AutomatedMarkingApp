// File: account_information_screen.dart
// Displays the user's account information, including full name, email, and account creation date.
// Allows editing of the full name through a dialog interface.
// Observes network status and updates UI accordingly using GetX state management.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/card/custom_card.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/overlay/offline_screen_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';

class AccountInformationScreen extends StatefulWidget {
  const AccountInformationScreen({super.key});

  @override
  State<AccountInformationScreen> createState() =>
      _AccountInformationScreenState();
}

class _AccountInformationScreenState extends State<AccountInformationScreen> {
  final controller = Get.find<SettingsController>();
  final networkController = Get.find<NetworkController>();

  // Initializes the screen and listens for online status changes to refresh data
  @override
  void initState() {
    super.initState();

    // Listen for network connectivity changes
    ever(networkController.isOnline, (isOnline) {
      if (isOnline) {
        // Trigger a refresh when the device goes online
        controller.fetchUserData();
      }
    });
  }

  // Builds the account info screen with editable and non-editable fields
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(CupertinoIcons.back),
        ),
        title: const Text(accountInformation),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
          await controller.fetchUserData();
        },
        child: Obx(() {
          final user = controller.getUserData();

          if (user == null && !networkController.isOnline.value) {
            return const OfflineScreen();
          }

          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(defaultSize),
            children: [
              Column(
                children: [
                  _buildEditableCard(
                      title: fullName,
                      icon: Icons.person,
                      value: controller.getUserData()?.fullName ?? "No Name"),
                  const SizedBox(height: 10),
                  _buildNonEditableCard(
                    title: emailAddress,
                    icon: Icons.email,
                    value: controller.getUserData()?.email ?? "No Email",
                  ),
                  const SizedBox(height: 10),
                  _buildNonEditableCard(
                    title: accountCreatedOn,
                    icon: Icons.calendar_month,
                    value: controller.getUserData()?.createdAt != null
                        ? DateFormat('yyyy-MM-dd HH:mm').format(user.createdAt!)
                        : "No Date",
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  // Builds a custom card widget with editable icon and tap action
  Widget _buildEditableCard({
    required String title,
    required IconData icon,
    required String value,
  }) {
    return CustomCard(
      icon: icon,
      title: title,
      subtitle: value,
      trailing: const Icon(Icons.edit),
      onTap: () => _showEditDialog(title, value),
    );
  }

  // Builds a custom card widget with static display for read-only fields
  Widget _buildNonEditableCard({
    required String title,
    required IconData icon,
    required String value,
  }) {
    return CustomCard(
      icon: icon,
      title: title,
      subtitle: value,
    );
  }

  // Opens a dialog to edit a text field (e.g., full name) and save changes
  void _showEditDialog(String title, String currentValue) {
    final formKey = GlobalKey<FormState>();
    final TextEditingController textController =
        TextEditingController(text: currentValue);

    showDialog(
      context: Get.context!,
      builder: (context) => GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: LoadingWrapperWidget(
          loadingStates: [controller.isLoadingUserData],
          child: CustomDialog(
            title: "Edit $title",
            contentWidget: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 5),
                  TextFormField(
                    controller: textController,
                    decoration: InputDecoration(
                      labelText: title,
                      hintText: title,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter your full name";
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                children: [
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
                  Expanded(
                    child: LoadingButton(
                      isLoading: controller.isLoadingUserData,
                      text: save,
                      expand: false,
                      formKey: formKey,
                      onValidationFailed: () => showCustomSnackbar(
                        "Edit Full Name Form Error",
                        "Please enter your full name.",
                        type: "error",
                      ),
                      onPressed: () async {
                        if (currentValue == textController.text.trim()) {
                          showCustomSnackbar(
                              "No Changes", "You haven't made any changes.");
                          return;
                        }
                        bool result = await controller.updateUserFullName(
                          textController.text.trim(),
                          controller.getUserData()!.userID!,
                        );
                        if (result) {
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
