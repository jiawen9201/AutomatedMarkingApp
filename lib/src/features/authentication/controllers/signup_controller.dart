// File: signup_controller.dart
// Description: Handles user registration and user creation logic using Firebase Authentication and Firestore.
// Manages loading state, performs registration, and shows appropriate feedback via snackbar.

import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/authentication/models/user_model.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';
import 'package:automark/src/repository/user_repository/user_repository.dart';

class SignUpController extends GetxController {
  final _userRepo = UserRepository.instance;
  final _authRepo = AuthenticationRepository.instance;

  // Loading state
  final isLoading = false.obs;

  /// Registers a user using email and password.
  /// Returns the UID if successful.
  Future<String?> registerUser(String email, String password) {
    return AuthenticationRepository.instance
        .createUserWithEmailAndPassword(email, password);
  }

  /// Creates a user record in Firestore after registration.
  /// Displays snackbar notifications for success or failure.
  Future<void> createUser(UserModel user) async {
    try {
      isLoading.value = true; // Show loading indicator
      String? userID = await registerUser(user.email, user.password!);
      await _userRepo.createUser(user, userID!);
      _authRepo.setInitialScreen(
          _authRepo.firebaseUser.value);
      showCustomSnackbar("Your account has been created.", "", type: "success");
    } catch (e) {
      showCustomSnackbar("Sign Up Failed", e.toString(), type: "error");
    } finally {
      isLoading.value = false; // Hide loading indicator
    }
  }
}
