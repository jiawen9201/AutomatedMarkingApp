// File: login_controller.dart
// Description: Handles login, password reset, and Google sign-in logic using AuthenticationRepository.
// Manages loading states and shows feedback using custom snackbars.

import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';
import 'package:automark/src/features/authentication/screens/login/login_screen.dart';

class LoginController extends GetxController {
  final _authRepo = AuthenticationRepository.instance;

  // Loading state
  final isLoading = false.obs;
  final isLoadingGoogleSSO = false.obs;

  /// Logs in user using email and password.
  Future<void> loginUser(String email, String password) async {
    try {
      isLoading.value = true; // Show loading indicator
      await _authRepo.loginWithEmailAndPassword(email, password);
      _authRepo.setInitialScreen(_authRepo.firebaseUser.value);
    } catch (e) {
      showCustomSnackbar("Login Failed", e.toString(), type: "error");
    } finally {
      isLoading.value = false; // Hide loading indicator
    }
  }

  /// Sends a password reset email and navigates back to login screen.
  Future<void> resetPassword(String email, BuildContext context) async {
    try {
      isLoading.value = true;
      await _authRepo.resetPasswordEmail(email);
      Navigator.pop(Get.context!);
      Get.to(
        () => const LoginScreen(),
        transition: Transition.rightToLeft,
      );
      showCustomSnackbar("Password reset email has been sent successfully.", "",
          type: "success");
    } catch (e) {
      showCustomSnackbar("Failed to Send Password Reset Email", e.toString(),
          type: "error");
    } finally {
      isLoading.value = false;
    }
  }

  /// Signs in user using Google Sign-In.
  Future<void> googleSignIn() async {
    try {
      isLoadingGoogleSSO.value = true;
      bool signedIn = await _authRepo.signInWithGoogle();
      if (signedIn) _authRepo.setInitialScreen(_authRepo.firebaseUser.value);
    } catch (e) {
      showCustomSnackbar("Google Sign In Failed", e.toString(), type: "error");
    } finally {
      isLoadingGoogleSSO.value = false;
    }
  }
}
