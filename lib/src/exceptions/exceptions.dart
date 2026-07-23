// File: exceptions.dart
// Custom exception class for handling various Firebase-related and general errors.

import 'package:automark/src/constants/app_constant.dart';

class TExceptions implements Exception {
  // Error message for the exception.
  final String message;

  // Constructor with a default error message.
  const TExceptions([this.message = 'An unknown error occurred.']);

  // Override the toString() method to return the error message.
  @override
  String toString() => message;

  // Factory constructor that generates specific exceptions based on an error code.
  factory TExceptions.fromCode(String code) {
    // Debug log to track which error code is being handled.
    logger.i("Handling error code: $code");

    // Switch case to handle different Firebase error codes and map them to custom messages.
    switch (code.trim()) {
      // Account-related error codes
      case 'email-already-in-use':
        return const TExceptions('An account already exists for that email.');
      case 'invalid-email':
        return const TExceptions('Email is not valid or badly formatted.');
      case 'weak-password':
        return const TExceptions('Please enter a stronger password.');
      case 'user-disabled':
        return const TExceptions(
            'This user has been disabled. Please contact support.');
      case 'user-not-found':
        return const TExceptions('Invalid details. Please create an account.');
      case 'wrong-password':
      case 'invalid-password':
        return const TExceptions('Incorrect password. Please try again.');
      // Error related to too many requests
      case 'too-many-requests':
        return const TExceptions('Too many attempts. Try again later.');
      // Invalid credentials error
      case 'invalid-credential':
        return const TExceptions(
            'Invalid email or password. Please check your details.');
      // Errors related to cancellation of sign-in process
      case 'popup-closed-by-user': // Handle Web-based SSO cancel
      case 'sign_in_canceled': // Handle Android cancel
        return const TExceptions('Sign-in was cancelled. Please try again.');
      // Error when sign-in method is not enabled
      case 'operation-not-allowed':
        return const TExceptions(
            'This sign-in method is not enabled. Contact support.');
      // Email-related errors
      case 'no-email':
        return const TExceptions('Email not found.');
      case 'no-user':
        return const TExceptions('No user signed in.');
      // Unsupported provider error during authentication
      case 'unsupported-provider':
        return const TExceptions('Reauthentication method not supported.');
      // Errors related to reauthentication requirements
      case 'requires-recent-login':
        return const TExceptions(
            'Reauthentication required because the operation is sensitive.');
      // Error for mismatched credentials
      case 'user-mismatch':
        return const TExceptions(
            "The provided credentials do not match your current account.");
      // Errors related to reauthentication cancellation or empty password
      case 'empty-password':
      case 'web-context-canceled':
        return const TExceptions(
            'Reauthentication was cancelled. Please try again.');
      // Network-related errors
      case 'network_error':
      case 'network-request-failed':
        return const TExceptions(
            'Network error. Please check your connection.');
      // Error when the file or object is not found
      case 'object-not-found':
        return const TExceptions('File not found.');
      // Permission error when accessing Firebase Storage
      case 'permission-denied':
        return const TExceptions(
            'Permission denied. Check Firebase Storage rules.');
      // Quota exceeded error for Firebase Storage
      case 'quota-exceeded':
        return const TExceptions(
            'Too many requests, Firebase Storage quota exceeded.');
      // Access error for Firestore
      case 'firestore_error':
        return const TExceptions(
            'An error occurred while accessing the database. Please try again later.');
      // Default case for any unknown or unexpected error codes
      default:
        return TExceptions('Unexpected error ($code). Please try again.');
    }
  }
}
