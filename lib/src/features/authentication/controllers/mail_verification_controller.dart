// File: mail_verification_controller.dart
// Description: Handles email verification logic using Firebase Auth.
// Sends verification email, periodically checks verification status, and redirects user when verified.

import 'dart:async';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';

class MailVerificationController extends GetxController {
  // Timer to periodically check email verification status
  // ignore: unused_field
  late Timer _timer;

  final _auth = FirebaseAuth.instance;
  final _authRepo = AuthenticationRepository.instance;

  @override
  void onInit() {
    super.onInit();
    sendVerificationEmail();
    setTimerForAutoRedirect();
  }

  /// Sends or resends a verification email to the current user.
  Future<void> sendVerificationEmail() async {
    try {
      await _authRepo.sendEmailVerification();
    } catch (e) {
      showCustomSnackbar("Invalid E-mail", e.toString(), type: "error");
    }
  }

  /// Starts a periodic timer to check if email is verified every 3 seconds.
  /// If verified, cancels timer and redirects the user to the initial screen.
  void setTimerForAutoRedirect() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _auth.currentUser?.reload();
      final user = _auth.currentUser;
      if (user?.emailVerified ?? true) {
        timer.cancel();
        _authRepo.setInitialScreen(user);
      }
    });
  }

  /// Manually checks email verification status.
  /// If verified, redirects the user to the initial screen.
  void manuallyCheckEmailVerificationStatus() {
    _auth.currentUser?.reload();
    final user = _auth.currentUser;
    if (user!.emailVerified) {
      _authRepo.setInitialScreen(user);
    }
  }
}
