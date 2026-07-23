// File: user_repository.dart
// Description: Handles Firestore operations related to user data, such as creation, retrieval, and updates.

import 'package:automark/src/exceptions/exceptions.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/authentication/models/user_model.dart';

class UserRepository extends GetxController {
  // Provides a singleton instance of UserRepository using GetX's dependency injection
  static UserRepository get instance => Get.find();
  final networkController = Get.find<NetworkController>();

  // Firestore database instance
  final _db = FirebaseFirestore.instance;

  /// Creates a new user document in Firestore using the provided user model and UID.
  Future<void> createUser(UserModel user, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      await _db.collection("users").doc(uid).set(user.toMap());
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Retrieves user details from Firestore using the UID.
  Future<UserModel?> getUserDetails(String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      var docSnapshot = await _db.collection("users").doc(uid).get();

      if (docSnapshot.exists) {
        // Return existing user details
        return UserModel.fromSnapshot(docSnapshot);
      } else {
        return null;
      }
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Updates the user's full name in Firestore.
  Future<void> updateUserFullName(String newFullName, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      await _db.collection("users").doc(uid).update({"fullName": newFullName});
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Updates the user's email address in Firestore.
  Future<void> updateUserEmail(String newEmail, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      await _db.collection('users').doc(uid).update({'email': newEmail});
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }
}
