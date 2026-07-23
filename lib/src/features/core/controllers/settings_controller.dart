// File: settings_controller.dart
// Description: Controller for managing user settings including account info, security, and downloads.

import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/repository/storage_repository/storage_repository.dart';
import 'package:automark/src/services/download/download_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/authentication/models/user_model.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';
import 'package:automark/src/repository/user_repository/user_repository.dart';

class SettingsController extends GetxController {
  final authRepo = AuthenticationRepository.instance;
  final _userRepo = UserRepository.instance;
  final _storageRepo = StorageRepository.instance;
  final _downloadService = Get.find<DownloadService>();

  var user = Rxn<UserModel>(); // Cached user data

  // Loading state
  final isLoading = false.obs;
  final isLoadingUserData = false.obs;
  final isLoadingChangeEmail = false.obs;
  final isLoadingChangePassword = false.obs;
  final isDownloading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData(); // Load user data on controller initialization
  }

  /// Fetch user details from repository and cache them
  Future<void> fetchUserData() async {
    try {
      isLoadingUserData.value = true; // Show loading indicator
      final fetchedUser = await _userRepo.getUserDetails(authRepo.getUserId);
      user.value = fetchedUser; // Store in cache
    } catch (e) {
      showCustomSnackbar("Failed to Fetch User Data", e.toString(),
          type: "error");
    } finally {
      isLoadingUserData.value = false; // Hide loading indicator
    }
  }

  /// Return cached user data
  UserModel? getUserData() {
    return user.value; // Return cached data
  }

  /// Update full name and refresh user data
  Future<bool> updateUserFullName(String newFullName, String userId) async {
    try {
      isLoadingUserData.value = true; // Show loading indicator
      await _userRepo.updateUserFullName(newFullName, userId);
      fetchUserData();
      showCustomSnackbar("Full name updated successfully.", "",
          type: "success");
      return true;
    } catch (e) {
      showCustomSnackbar("Failed to Update Full Name", e.toString(),
          type: "error");
      return false;
    } finally {
      isLoadingUserData.value = false; // Hide loading indicator
    }
  }

  /// Log out current user
  Future<void> logout() async {
    try {
      isLoading.value = true; // Show loading indicator
      await authRepo.logout();
    } catch (e) {
      showCustomSnackbar("Logout Failed", e.toString(), type: "error");
    } finally {
      isLoading.value = false; // Hide loading indicator
    }
  }

  /// Delete user account after confirming password
  Future<void> deleteUserAccount(
      {required BuildContext context,
      required Future<String?> Function() askUserForPassword}) async {
    try {
      isLoading.value = true; // Show loading indicator
      final result = await authRepo.deleteUserAccount(
          context: context, askUserForPassword: askUserForPassword);
      if (result) {
        logout();
        showCustomSnackbar("User account has been deleted successfully.", "",
            type: "success");
      } else {
        return;
      }
    } catch (e) {
      showCustomSnackbar("Failed to Delete User Account", e.toString(),
          type: "error");
    } finally {
      isLoading.value = false; // Hide loading indicator
    }
  }

  /// Change user's email with re-authentication
  Future<void> changeEmail(String newEmail, String password) async {
    try {
      isLoadingChangeEmail.value = true;
      bool isReAuthenticated = await authRepo.reAuthenticateUser(password);

      if (!isReAuthenticated) {
        showCustomSnackbar("Failed to Change Email",
            "Re-authentication failed (password incorrect).",
            type: "error");
        return;
      }
      bool isEmailUpdated = await authRepo.updateUserEmail(newEmail);
      if (isEmailUpdated) {
        showCustomSnackbar(
            "Verification email sent to $newEmail. Please verify the email before logging in with new email.",
            "",
            type: "success",
            duration: 5);
        await authRepo.logoutAfterAccountSecurityChange();
      }
    } catch (e) {
      showCustomSnackbar("Failed to Change Email", e.toString(), type: "error");
    } finally {
      isLoadingChangeEmail.value = false; // Hide loading indicator
    }
  }

  /// Convert SSO account to email/password account
  Future<void> convertSSOToEmail(String password) async {
    try {
      isLoadingChangeEmail.value = true;
      bool converted = await authRepo.convertSSOToEmailPassword(password);

      if (converted) {
        showCustomSnackbar(
            "Email/password login added successfully. Please verify the email address and log in again, then you will be ready to change your email.",
            "",
            type: "success",
            duration: 5);
        await authRepo.logoutAfterAccountSecurityChange();
      }
    } catch (e) {
      showCustomSnackbar("Failed to Add Email/Password Login", e.toString(),
          type: "error");
    } finally {
      isLoadingChangeEmail.value = false;
    }
  }

  /// Change user's password with re-authentication
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      isLoadingChangePassword.value = true; // Show loading indicator
      bool isReAuthenticated =
          await authRepo.reAuthenticateUser(currentPassword);
      if (!isReAuthenticated) {
        showCustomSnackbar("Failed to Change Password",
            "Re-authentication failed (old password incorrect).",
            type: "error");
        return;
      }
      bool isPasswordUpdated = await authRepo.updateUserPassword(newPassword);
      if (isPasswordUpdated) {
        showCustomSnackbar(
            "Password changed successfully. Please login again with the new password.",
            "",
            type: "success");
        await authRepo.logoutAfterAccountSecurityChange();
      }
    } catch (e) {
      showCustomSnackbar("Failed to Change Password", e.toString(),
          type: "error");
    } finally {
      isLoadingChangePassword.value = false; // Hide loading indicator
    }
  }

  /// Download PDF user manual from cloud storage
  Future<void> downloadGuidelines() async {
    try {
      isDownloading.value = true;
      String filePath =
          "files/Automark App Manual.pdf";
      String? downloadURL = await _storageRepo.getDownloadURL(filePath);

      if (downloadURL == null) {
        showCustomSnackbar(
            "Download Failed", "Unable to retrieve download URL.",
            type: "error");
        return;
      }

      String? result = await _downloadService.downloadFile(
          downloadURL, "Automark_App_Manual.pdf");

      if (result.startsWith("Error:")) {
        showCustomSnackbar(
            "Download Failed", result.replaceFirst("Error: ", ""),
            type: "error");
      } else {
        showDownloadSnackbar(
            result, result.split("${_downloadService.downloadDir.path}/").last);
      }
    } catch (e) {
      showCustomSnackbar("Error Downloading File", e.toString(), type: "error");
    } finally {
      isDownloading.value = false;
    }
  }
}
