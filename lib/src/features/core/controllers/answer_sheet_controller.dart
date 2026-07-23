// File: answer_sheet_controller.dart
// Description: Controller for managing answer sheet-related operations such as
// fetching, updating, marking, and deleting. Uses concurrency to handle 
// batch image marking and deletion efficiently. Handles loading states and feedback UI.

import 'dart:io';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/app_constant.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/marked_sheet_screen.dart';
import 'package:automark/src/repository/answer_sheet_repository/answer_sheet_repository.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pool/pool.dart';

class AnswerSheetController extends GetxController {
  final _authRepo = AuthenticationRepository.instance;
  final _answerSheetRepo = AnswerSheetRepository.instance;

  // Loading state
  final isLoading = false.obs;
  final isMarking = false.obs;
  final isLoadingUpdate = false.obs;
  final isLoadingDelete = false.obs;

  // Cached answerSheets
  final Rxn<List<AnswerSheetModel>> answerSheets =
      Rxn<List<AnswerSheetModel>>();

  final String quizID; // Store the quizID

  // Constructor initializes the controller with quiz ID
  AnswerSheetController(this.quizID);

  @override
  void onInit() {
    super.onInit();
    fetchAnswerSheetData(); // Load answer sheets on init
  }

  /// Fetches all answer sheets associated with the quiz.
  /// Caches the result in the `answerSheets` observable.
  Future<void> fetchAnswerSheetData() async {
    try {
      isLoading.value = true;
      final fetchedAnswerSheets = await _answerSheetRepo.getAnswerSheetsByQuiz(
          quizID, _authRepo.getUserId);
      answerSheets.value = fetchedAnswerSheets;
    } catch (e) {
      showCustomSnackbar("Failed to Fetch Answer Sheets", e.toString(),
          type: "error");
    } finally {
      isLoading.value = false;
    }
  }

  /// Returns the cached list of answer sheets.
  List<AnswerSheetModel>? getAnswerSheetData() {
    return answerSheets.value;
  }

  /// Updates an existing answer sheet with new data.
  /// Shows a snackbar on success or failure and navigates to the updated result screen.
  Future<void> updateAnswerSheet(
      AnswerSheetModel answerSheet, QuizModel quiz) async {
    try {
      isLoadingUpdate.value = true; // Show loading indicator
      await _answerSheetRepo.updateAnswerSheet(
          answerSheet, quiz.quizID!, _authRepo.getUserId);
      fetchAnswerSheetData();
      Get.back();
      Get.back();
      Get.to(() => MarkedSheetScreen(quiz: quiz, answerSheet: answerSheet),
          transition: Transition.rightToLeft);
      showCustomSnackbar("Answer sheet updated successfully.", "",
          type: "success");
    } catch (e) {
      showCustomSnackbar("Failed to Update Answer Sheet", e.toString(),
          type: "error");
    } finally {
      isLoadingUpdate.value = false; // Hide loading indicator
    }
  }

  /// Performs automatic marking of a list of answer sheet images.
  /// Converts images to base64, calls backend marking, and collects successful results.
  /// Displays error messages in case of failure.
  Future<List<AnswerSheetModel>> markAnswerSheets(
    String quizID,
    List<File> imageFiles,
  ) async {
    final List<AnswerSheetModel> successfulSheets = [];
    final List<String> errorMessages = [];
    final pool = Pool(2);
    final List<Future<void>> tasks = [];

    isMarking.value = true;
    try {
      for (final file in imageFiles) {
        final task = pool.withResource(() async {
          try {
            final base64Image =
                await _answerSheetRepo.convertToJpegBase64(file);
            final result = await _answerSheetRepo.markAnswerSheet(
              quizID,
              _authRepo.getUserId,
              base64Image,
            );
            if (result != null) {
              successfulSheets.add(result);
            }
          } catch (e) {
            logger.e("Error marking sheet: $e");
            errorMessages.add(e.toString());
          }
        });

        tasks.add(task);
      }

      await Future.wait(tasks); // Wait for all marking tasks
    } finally {
      isMarking.value = false;
      await pool.close(); // Close the pool after all tasks
    }
    if (errorMessages.isNotEmpty) {
      showCustomSnackbar(
        "Perform Marking Failed",
        errorMessages.join('\n'),
        type: "error",
      );

      return [];
    }

    fetchAnswerSheetData();
    return successfulSheets;
  }

  /// Deletes one or more answer sheets from the specified quiz.
  /// Uses concurrency to speed up deletion and shows appropriate feedback.
  /// Also handles navigation after completion.
  Future<void> deleteAnswerSheets(String quizID, List<String> sheetIDs,
      BuildContext context, bool callFromAnswerSheetPage) async {
    final List<String> errorMessages = [];
    final pool = Pool(2); // Limit concurrency to 5
    final List<Future<void>> tasks = [];

    isLoadingDelete.value = true;

    try {
      for (final sheetID in sheetIDs) {
        final task = pool.withResource(() async {
          try {
            await _answerSheetRepo.deleteAnswerSheet(
              quizID,
              sheetID,
              _authRepo.getUserId,
            );
          } catch (e) {
            logger.e("Failed to delete $sheetID: $e");
            errorMessages.add(e.toString());
          }
        });

        tasks.add(task);
      }

      await Future.wait(tasks);
    } finally {
      await pool.close();
      isLoadingDelete.value = false;
    }

    fetchAnswerSheetData();

    // Handle navigation depending on where the deletion was triggered
    if (callFromAnswerSheetPage) {
      Navigator.pop(Get.context!);
      Navigator.pop(Get.context!);
    } else {
      Navigator.pop(Get.context!);
    }

    // Show error if any deletions failed
    if (errorMessages.isNotEmpty) {
      showCustomSnackbar(
        "Failed to Delete Answer Sheet${sheetIDs.length > 1 ? 's' : ''}",
        errorMessages.join('\n'),
        type: "error",
      );
    }

    // Show success message
    showCustomSnackbar(
      "Answer sheet${sheetIDs.length > 1 ? 's' : ''} deleted successfully.",
      "",
      type: "success",
    );
  }
}
