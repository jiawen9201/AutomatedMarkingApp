// File: user_model.dart
// Model representing a user, including methods to convert between Firestore data and model object.

import 'package:automark/src/exceptions/exceptions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  // Firestore document ID (nullable)
  final String? userID;

  // Full name of the user
  String fullName;

  // Email address of the user
  String email;

  // User's password (nullable, typically not stored in this model but used for authentication)
  String? password;

  // Timestamp of when the user was created
  final DateTime? createdAt;

  // Constructor to create a UserModel instance with user data
  UserModel({
    this.userID,
    required this.email,
    this.password,
    required this.fullName,
    this.createdAt,
  });

  // Create a UserModel instance from Firestore document snapshot
  factory UserModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      throw const TExceptions(
          "User document data is null."); // Handle case where no data is found
    }

    return UserModel(
      userID: snapshot.id, // Assign Firestore document ID
      email: data["email"] ??
          '', // Extract email, defaulting to empty string if not found
      fullName: data["fullName"] ??
          'Unknown User', // Extract full name, defaulting to 'Unknown User' if not found
      createdAt: (data["createdAt"] as Timestamp?)
          ?.toDate(), // Convert Firestore timestamp to DateTime
    );
  }

  // Convert UserModel instance to Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      "fullName": fullName, // Store user's full name
      "email": email, // Store user's email
      "createdAt": FieldValue
          .serverTimestamp(), // Auto-generate timestamp for user creation time
    };
  }
}
