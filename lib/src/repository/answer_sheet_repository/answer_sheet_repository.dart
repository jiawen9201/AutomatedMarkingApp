/// File: answer_sheet_repository.dart
///
/// This file defines the AnswerSheetRepository class which provides
/// methods for managing answer sheet data in Firebase Firestore and Firebase Storage.
/// 
/// Responsibilities include:
/// - Creating, retrieving, updating, and deleting answer sheets.
/// - Interfacing with a Cloud Function for automated marking.
/// - Handling image conversion to base64 for transmission.
/// - Managing exceptions and network checks.
///
/// Used as a centralized service throughout the app to interact with
/// answer sheet data securely and efficiently.
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_helper_utils/flutter_helper_utils.dart';
import 'package:image/image.dart' as img;
import 'package:automark/src/constants/app_constant.dart';
import 'package:automark/src/exceptions/exceptions.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Converts an image at the given path to a resized, JPEG-encoded Base64 string.
Future<String> convertImageAsync(String path) async {
  final file = File(path);
  final bytes = file.readAsBytesSync();
  final decodedImage = img.decodeImage(bytes);
  if (decodedImage == null) throw Exception("Failed to decode image");

  final resized = img.copyResize(
    decodedImage,
    width: decodedImage.width > 1280 ? 1280 : decodedImage.width,
    interpolation: img.Interpolation.linear,
  );

  // Encode as JPEG with quality 80 (much faster than PNG)
  final jpgBytes = img.encodeJpg(resized, quality: 80);

  return base64Encode(jpgBytes);
}

/// Wrapper function to be used with Flutter's isolate/compute.
Future<String> convertImageAsyncWrapper(String path) async {
  return await convertImageAsync(path);
}

/// Repository for managing answer sheets in Firebase Firestore.
class AnswerSheetRepository extends GetxController {
  // Provides a singleton instance of the repository.
  static AnswerSheetRepository get instance => Get.find();
  final networkController = Get.find<NetworkController>();

  // Firestore database instance.
  final _db = FirebaseFirestore.instance;

  /// Creates a new answer sheet document under a quiz for the given user.
  Future<void> createAnswerSheet(
      String quizID, AnswerSheetModel answerSheet, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quizID)
          .collection("answerSheets")
          .doc() // Generates a unique document ID automatically.
          .set(answerSheet.toMap());
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Retrieves all answer sheets for a specific quiz and user.
  Future<List<AnswerSheetModel>> getAnswerSheetsByQuiz(
      String quizID, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      QuerySnapshot<Map<String, dynamic>> snapshot = await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quizID)
          .collection("answerSheets")
          .orderBy("studentName", descending: false) // Orders by student name.
          .get();

      return snapshot.docs
          .map((doc) => AnswerSheetModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Retrieves a single answer sheet by ID for a specific quiz and user.
  Future<AnswerSheetModel?> getAnswerSheet(
      String quizID, String sheetID, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      var docSnapshot = await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quizID)
          .collection("answerSheets")
          .doc(sheetID)
          .get();

      if (docSnapshot.exists) {
        return AnswerSheetModel.fromSnapshot(docSnapshot);
      }
      return null;
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Updates an existing answer sheet document with new data.
  Future<void> updateAnswerSheet(
      AnswerSheetModel answerSheet, String quizID, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quizID)
          .collection("answerSheets")
          .doc(answerSheet.sheetID)
          .update(answerSheet.toMap());
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }

  /// Converts an image file to Base64 in a separate isolate.
  Future<String> convertToJpegBase64(File imageFile) {
    return compute(convertImageAsyncWrapper, imageFile.path);
  }

  /// Sends the answer sheet image to a Cloud Function for automated marking.
  ///
  /// If successful, returns the marked [AnswerSheetModel], or null if not available.
  Future<AnswerSheetModel?> markAnswerSheet(
    String quizID,
    String uid,
    String base64Image,
  ) async {
    try {
      networkController.checkConnectionBeforeAPICall();

      // Initialize Firebase Functions instance
      final HttpsCallable callable =
          FirebaseFunctions.instance.httpsCallable('perform_marking');

      // Call the Cloud Function
      final result = await callable.call(<String, dynamic>{
        'quizId': quizID,
        'image': base64Image,
      });
      final data = result.data as Map<String, dynamic>?;

      if (data != null && data['success'] == true) {
        logger.i("Answer sheet marked successfully");

        final String sheetID = data['sheetID'] ?? '';

        if (sheetID.isNotEmpty) {
          final AnswerSheetModel? markedAnswerSheet =
              await getAnswerSheet(quizID, sheetID, uid);

          if (markedAnswerSheet.isNotNull) {
            return markedAnswerSheet;
          }
        }
      } else {
        final errorMessage = data?['message'] ?? 'Unknown error';
        logger.e("Failed to mark answer sheet: $errorMessage");
        throw const TExceptions("Unable to mark answer sheet.");
      }
    } catch (e) {
      // Handle any errors during the request.
      final ex = e is TExceptions
          ? e
          : const TExceptions(); // Ensure it's a `TExceptions` instance.
      logger.e(
          "Exception occurred during answer sheet marking: $e"); // Log exception details.
      throw ex; // Rethrow the exception to be handled by the caller.
    }
    return null;
  }

  /// Deletes the specified answer sheet from both Firestore and Firebase Storage.
  Future<void> deleteAnswerSheet(
      String quizID, String sheetID, String uid) async {
    try {
      networkController.checkConnectionBeforeAPICall();

      // Delete Firestore document
      await _db
          .collection("users")
          .doc(uid)
          .collection("quizzes")
          .doc(quizID)
          .collection("answerSheets")
          .doc(sheetID)
          .delete();

      // Delete associated image from Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child("answer_sheets/$uid/$quizID/$sheetID.jpg");
      await storageRef.delete();
    } catch (e) {
      final ex = e is TExceptions ? e : TExceptions.fromCode('firestore_error');
      throw ex;
    }
  }
}
