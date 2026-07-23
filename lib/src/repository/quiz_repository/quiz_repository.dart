// File: quiz_repository.dart
// Description: This file defines the `QuizRepository` class which handles the creation, 
// retrieval, updating, and deletion of quizzes from Firestore. It also integrates with 
// Firebase Cloud Functions to remark answer sheets when the answer key is changed and 
// to delete quiz data including subcollections and Storage files.

import 'package:automark/src/constants/app_constant.dart';
import 'package:automark/src/exceptions/exceptions.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';

class QuizRepository extends GetxController {
  // Provides a singleton instance of QuizRepository using GetX's dependency injection
  static QuizRepository get instance => Get.find();
  final networkController = Get.find<NetworkController>();

  // Firestore database instance
  final _db = FirebaseFirestore.instance;

  /// Creates and saves a new quiz to Firestore under a specific user.
  Future<void> createQuiz(QuizModel quiz, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      // Create a new document reference (Firebase generates an ID)
      DocumentReference quizRef =
          _db.collection("users").doc(uid).collection("quizzes").doc();

      // Save the quiz data with the generated ID
      await quizRef.set(quiz.toMap());
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Retrieves all quizzes for a user ordered by creation date.
  Future<List<QuizModel>> getAllQuizzes(String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      QuerySnapshot<Map<String, dynamic>> snapshot = await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .orderBy("createdAt", descending: true)
          .get();

      return snapshot.docs.map((doc) => QuizModel.fromSnapshot(doc)).toList();
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Retrieves a specific quiz by its ID from Firestore. (Deprecated)
  Future<QuizModel?> getQuizById(String quizID, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      var docSnapshot = await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quizID)
          .get();

      if (docSnapshot.exists) {
        return QuizModel.fromSnapshot(docSnapshot);
      }
      return null;
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Updates an existing quiz in Firestore and remarks answer sheets if needed.
  Future<void> updateQuiz(
      QuizModel quiz, String uid, bool isAnswerKeyChanged) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quiz.quizID)
          .update(quiz.toMap(isUpdate: true));

      if (isAnswerKeyChanged) {
        await remarkQuizAnswerSheets(quiz.quizID!);
      }
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Calls a Cloud Function to remark all answer sheets when the answer key is updated.
  Future<void> remarkQuizAnswerSheets(String quizID) async {
    try {
      // Initialize Firebase Functions instance
      final HttpsCallable callable =
          FirebaseFunctions.instance.httpsCallable('remark_answer_sheet');

      // Call the Cloud Function
      final result = await callable.call(<String, dynamic>{
        'quizId': quizID,
      });

      // Handle the result of the function call
      if (result.data['success']) {
        logger.i("All answer sheets in quiz remarked successfully");
      } else {
        // If the response contains an error, extract the message or provide a default.
        final errorMessage = result.data["message"];
        logger.e(
            "Failed to remark answer sheets in quiz: $errorMessage"); // Log failure.
        throw const TExceptions(
            "Unable to remark answer sheets in quiz."); // Throw custom exception.
      }
    } catch (e) {
      // Handle any errors during the request.
      final ex = e is TExceptions
          ? e
          : const TExceptions(); // Ensure it's a `TExceptions` instance.
      logger.e(
          "Exception occurred during answer sheets remark in quiz: $e"); // Log exception details.
      throw ex; // Rethrow the exception to be handled by the caller.
    }
  }

  /// Calls a Cloud Function to delete quiz data from Firestore and Storage.
  Future<void> deleteQuiz(String quizID) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      // Initialize Firebase Functions instance
      final HttpsCallable callable =
          FirebaseFunctions.instance.httpsCallable('delete_quiz_data');

      // Call the Cloud Function
      final result = await callable.call(<String, dynamic>{
        'quizId': quizID,
      });

      // Handle the result of the function call
      if (result.data['success']) {
        logger.i("Quiz deleted successfully");
      } else {
        // If the response contains an error, extract the message or provide a default.
        final errorMessage = result.data["message"];
        logger.e("Failed to delete quiz: $errorMessage"); // Log failure.
        throw const TExceptions(
            "Unable to delete quiz data from Firestore and Storage."); // Throw custom exception.
      }
    } catch (e) {
      // Handle any errors during the request.
      final ex = e is TExceptions
          ? e
          : const TExceptions(); // Ensure it's a `TExceptions` instance.
      logger.e(
          "Exception occurred during quiz deletion: $e"); // Log exception details.
      throw ex; // Rethrow the exception to be handled by the caller.
    }
  }
}
