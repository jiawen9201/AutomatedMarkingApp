// File: authentication_repository.dart
// Description: This file defines the `AuthenticationRepository` class, which handles all user 
// authentication-related operations such as sign up, login, password reset, Google sign-in, 
// email verification, logout, and user account deletion. It also manages user data using 
// FirebaseAuth, Firestore, and Cloud Functions, and supports reauthentication and 
// conversion from SSO to email/password login.

import 'package:automark/src/constants/app_constant.dart';
import 'package:automark/src/features/authentication/models/user_model.dart';
import 'package:automark/src/features/authentication/screens/login/login_screen.dart';
import 'package:automark/src/features/authentication/screens/mail_verification/mail_verification_screen.dart';
import 'package:automark/src/features/core/controllers/quiz_controller.dart';
import 'package:automark/src/features/core/controllers/settings_controller.dart';
import 'package:automark/src/features/core/screens/home/home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/authentication/screens/welcome/welcome_screen.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:automark/src/exceptions/exceptions.dart';
import 'package:automark/src/repository/user_repository/user_repository.dart';

class AuthenticationRepository extends GetxController {
  // Provides a singleton instance of StorageRepository using GetX's dependency injection
  static AuthenticationRepository get instance => Get.find();

  final _userRepo = UserRepository.instance;

  // Firestore database instance.
  final _db = FirebaseFirestore.instance;

  // Firebase Auth instance and user state
  final _auth = FirebaseAuth.instance;
  late final Rx<User?> firebaseUser;

  // Getters for user properties
  User? get _firebaseUser => firebaseUser.value;
  String get getUserId => _firebaseUser?.uid ?? "";
  String get getUserEmail => _firebaseUser?.email ?? "";

  @override

  /// Called when the controller is ready. Initializes user state stream and navigates to the initial screen based on login status.
  void onReady() {
    firebaseUser = Rx<User?>(_auth.currentUser);
    firebaseUser.bindStream(_auth.userChanges());
    setInitialScreen(firebaseUser.value);
  }

  /// Sets the initial screen based on whether the user is logged in and their email is verified.
  void setInitialScreen(User? user) {
    // If no user, navigate to the welcome screen, else to the home screen or email verification
    user == null
        ? Get.offAll(
            () => const WelcomeScreen(),
            transition: Transition.rightToLeft,
          )
        : user.emailVerified
            ? Get.offAll(
                () => const HomeScreen(),
                transition: Transition.rightToLeft,
              )
            : Get.offAll(
                () => const MailVerificationScreen(),
                transition: Transition.rightToLeft,
              );
  }

  /// Registers a new user with an email and password using FirebaseAuth.
  Future<String?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return getUserId; // Return user ID after successful registration
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Logs in a user with email and password. Updates Firestore user data if successful (for cases where user changed their authentication email).
  Future<void> loginWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email, password: password);

      User? user = userCredential.user;
      if (user != null) {
        // Update user email in Firestore
        await _userRepo.updateUserEmail(user.email!, user.uid);
      }
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Sends an email verification link to the currently signed-in user.
  Future<void> sendEmailVerification() async {
    try {
      _auth.currentUser?.sendEmailVerification(); // Send email verification
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Sends a password reset email to the given address.
  Future<void> resetPasswordEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
          email: email); // Send password reset email
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Signs in a user using Google Sign-In and updates/creates Firestore user record.
  Future<bool> signInWithGoogle() async {
    try {
      // Trigger Google Sign-In
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        throw TExceptions.fromCode(
            "popup-closed-by-user"); // User cancelled the sign-in process
      }

      // Obtain authentication details from Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create Firebase credential from Google auth
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with Google credentials
      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      User? user = userCredential.user;

      // Update Firestore if user exists, create user doc if it is the first Google sign in
      if (user != null) {
        final UserModel? userDoc = await _userRepo.getUserDetails(user.uid);
        if (userDoc != null) {
          await _userRepo.updateUserEmail(user.email!, user.uid);
        } else {
          // Create a new user model
          final newUser = UserModel(
            email: user.email ?? '',
            fullName: user.displayName ?? '',
          );

          // Store new user details in Firestore
          await _userRepo.createUser(newUser, user.uid);
        }
      }

      return true; // Successful sign-in
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } on PlatformException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any platform-specific error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Signs out the current user from Firebase and Google, clears controllers, and navigates to WelcomeScreen.
  Future<void> logout() async {
    try {
      Get.delete<SettingsController>(force: true); // Delete controller instance
      Get.delete<QuizController>(force: true); // Delete controller instance
      // Sign out the user from Google and Firebase
      await GoogleSignIn().signOut();
      await _auth.signOut();
      // Navigate to welcome screen after logout
      Get.offAll(
        () => const WelcomeScreen(),
        transition: Transition.rightToLeft,
      );
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Deletes the currently signed-in user’s account after reauthentication and deletion of associated Firestore and Storage data via Cloud Functions.
  Future<bool> deleteUserAccount({
    required BuildContext context,
    required Future<String?> Function() askUserForPassword,
  }) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) {
        throw FirebaseAuthException(code: 'no-user'); // No user to delete
      }

      // Reauthenticate the user
      bool reauthenticated =
          await reAuthenticateUserForDelete(context, user, askUserForPassword);
      if (!reauthenticated) {
        return false; // User canceled or failed reauthentication
      }

      // Delete Firestore document and its subcollections
      await deleteUserData();

      // Delete user from Firebase Authentication
      await user.delete();

      return true;
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Handles user reauthentication depending on their sign-in method (Google or Email/Password).
  Future<bool> reAuthenticateUserForDelete(BuildContext context, User user,
      Future<String?> Function() askUserForPassword) async {
    try {
      final providerData = user.providerData.first;

      if (providerData.providerId == GoogleAuthProvider().providerId) {
        await user.reauthenticateWithProvider(GoogleAuthProvider());
      } else if (providerData.providerId == EmailAuthProvider.PROVIDER_ID) {
        String? email = user.email;
        if (email == null) {
          throw FirebaseAuthException(code: 'no-email');
        }

        String? password = await askUserForPassword();
        if (password == null || password.isEmpty) {
          throw FirebaseAuthException(code: 'empty-password'); // User canceled
        }

        AuthCredential credential =
            EmailAuthProvider.credential(email: email, password: password);
        await user.reauthenticateWithCredential(credential);
      } else {
        throw FirebaseAuthException(code: 'unsupported-provider');
      }

      return true; // Reauthentication successful
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential') {
        throw TExceptions.fromCode('invalid-password'); // Invalid password
      }
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Calls a Firebase Cloud Function to delete user's Firestore document and storage folder.
  Future<void> deleteUserData() async {
    try {
      // Initialize Firebase Functions instance
      final HttpsCallable callable =
          FirebaseFunctions.instance.httpsCallable('delete_user_data');

      // Call the Cloud Function
      final result = await callable.call();

      // Handle the result of the function call
      if (result.data['success']) {
        logger.i("User deleted successfully");
      } else {
        // If the response contains an error, extract the message or provide a default.
        final errorMessage = result.data["message"];
        logger.e("Failed to delete user: $errorMessage"); // Log failure.
        throw const TExceptions(
            "Unable to delete user data from Firestore and Storage."); // Throw custom exception.
      }
    } catch (e) {
      // Handle any errors during the request.
      final ex = e is TExceptions
          ? e
          : const TExceptions(); // Ensure it's a `TExceptions` instance.
      logger.e(
          "Exception occurred during user deletion: $e"); // Log exception details.
      throw ex; // Rethrow the exception to be handled by the caller.
    }
  }

  /// Reauthenticates a user with their current password for secure operations.
  Future<bool> reAuthenticateUser(String password) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return false;

      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Updates the signed-in user's password to a new one.
  Future<bool> updateUserPassword(String newPassword) async {
    try {
      User? user = _auth.currentUser; // Get the current user from Firebase
      if (user == null) return false; // If there is no user, return false

      await user.updatePassword(newPassword); // Update the user's password
      return true; // Return true if password update is successful
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Signs the user out and returns to the Welcome screen from the mail verification page.
  Future<void> backToWelcomePageFromMailVerification() async {
    try {
      Get.delete<SettingsController>(force: true); // Delete controller instance
      Get.delete<QuizController>(force: true); // Delete controller instance
      // Sign out the user from Google and Firebase
      await GoogleSignIn().signOut();
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Logs the user out and navigates to the Login screen after an account update.
  Future<void> logoutAfterAccountSecurityChange() async {
    try {
      Get.delete<SettingsController>(force: true); // Delete controller instance
      Get.delete<QuizController>(force: true); // Delete controller instance
      // Sign out the user from Google and Firebase
      await GoogleSignIn().signOut();
      await _auth.signOut();
      // Navigate to login screen after logout
      Get.offAll(
        () => const LoginScreen(),
        transition: Transition.rightToLeft,
      );
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Requests email update verification and checks for existing email conflicts in Firestore.
  Future<bool> updateUserEmail(String newEmail) async {
    try {
      User? user = _auth.currentUser; // Get the current user from Firebase
      if (user == null) return false; // If there is no user, return false

      // Check if the new email already exists in Firestore
      bool exists = await doesEmailExistInFirestore(newEmail);
      // If the email exists, throw an error
      if (exists) {
        throw FirebaseAuthException(
          code: "email-already-in-use",
        );
      }
      // Update the user's email if it doesn't exist in Firestore
      await user.verifyBeforeUpdateEmail(newEmail);
      return true;
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }

  /// Checks Firestore to determine if a given email is already registered.
  Future<bool> doesEmailExistInFirestore(String email) async {
    var query = await _db
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    return query
        .docs.isNotEmpty; // Return true if email exists, otherwise false
  }

  /// Determines if the current user is using email/password login method.
  bool isEmailPasswordUser() {
    User? user = _auth.currentUser; // Get the current user from Firebase
    if (user == null) return false; // If no user is signed in, return false
    return user.providerData.any((info) =>
        info.providerId ==
        "password"); // Check if the user is using email/password authentication
  }

  /// Converts an SSO (Google) authenticated account to email/password by linking credentials.
  Future<bool> convertSSOToEmailPassword(String newPassword) async {
    try {
      User? user = _auth.currentUser; // Get the current user from Firebase
      if (user == null) return false; // If there is no user, return false

      // Create email/password credentials using the current user's email and new password
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: newPassword,
      );

      // Link the email/password credential to the current SSO account
      await user.linkWithCredential(credential);

      // Send verification email to the user after linking the new credential
      await _auth.currentUser?.sendEmailVerification();
      return true;
    } on FirebaseAuthException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex; // Throw a custom exception if any Firebase error occurs
    } catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex; // Catch other general errors
    }
  }
}
