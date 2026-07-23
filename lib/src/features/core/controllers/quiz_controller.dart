// File: quiz_controller.dart
// Description: Handles quiz creation, update, deletion, answer scheme upload,
// and report export using GetX for state management. Interacts with repositories
// and services to perform core quiz operations.

import 'dart:typed_data';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/app_constant.dart';
import 'package:automark/src/features/core/screens/home/quiz_details_screen.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';
import 'package:automark/src/repository/quiz_repository/quiz_repository.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/home_screen.dart';
import 'package:automark/src/features/core/screens/home/created_quiz_screen.dart';
import 'package:automark/src/repository/storage_repository/storage_repository.dart';
import 'package:automark/src/services/download/download_service.dart';
import 'package:automark/src/services/file_upload/file_upload_service.dart';
import 'package:automark/src/services/report/save_temp_and_open_file.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:pool/pool.dart';

class QuizController extends GetxController {
  final _authRepo = AuthenticationRepository.instance;
  final _quizRepo = QuizRepository.instance;
  final _storageRepo = StorageRepository.instance;
  final _fileUploadService = Get.find<FileUploadService>();
  final _downloadService = Get.find<DownloadService>();

  // Observable loading states for different operations
  final isLoading = false.obs;
  final isLoadingCreate = false.obs;
  final isLoadingUpdate = false.obs;
  final isLoadingDelete = false.obs;
  final isReadingFile = false.obs;
  final isDownloading = false.obs;

  // Cached list of quizzes
  final Rxn<List<QuizModel>> quizzes = Rxn<List<QuizModel>>();

  @override
  void onInit() {
    super.onInit();
    fetchQuizData(); // Load quizzes on controller init
  }

  /// Fetches all quizzes from Firestore and caches them
  Future<void> fetchQuizData() async {
    try {
      isLoading.value = true; // Show loading indicator
      final fetchedQuiz = await _quizRepo.getAllQuizzes(_authRepo.getUserId);
      quizzes.value = fetchedQuiz; // Cache the fetched quizzes
    } catch (e) {
      showCustomSnackbar("Failed to Fetch Quizzes", e.toString(),
          type: "error");
    } finally {
      isLoading.value = false; // Hide loading indicator
    }
  }

  /// Returns the cached list of quizzes (used by UI)
  List<QuizModel>? getQuizData() {
    return quizzes.value; // Return cached data
  }

  /// Creates a new quiz and navigates back to home on success
  Future<void> createQuiz(QuizModel quiz) async {
    try {
      isLoadingCreate.value = true; // Show loading indicator
      await _quizRepo.createQuiz(quiz, _authRepo.getUserId);
      fetchQuizData();
      Get.offAll(
        () => const HomeScreen(),
        transition: Transition.rightToLeft,
      );
      showCustomSnackbar("New quiz created successfully.", "", type: "success");
    } catch (e) {
      showCustomSnackbar("Failed to Create New Quiz", e.toString(),
          type: "error");
    } finally {
      isLoadingCreate.value = false; // Hide loading indicator
    }
  }

  /// Updates an existing quiz and shows regrading message if answer key changed
  Future<void> updateQuiz(
      QuizModel quiz, bool isAnswerKeyChanged, bool isQuizNoAnswerSheet) async {
    try {
      isLoadingUpdate.value = true; // Show loading indicator
      await _quizRepo.updateQuiz(quiz, _authRepo.getUserId, isAnswerKeyChanged);
      fetchQuizData();
      Get.offAll(
        () => const HomeScreen(),
        transition: Transition.rightToLeft,
      );
      Get.to(
        () => CreatedQuizScreen(quiz: quiz),
        transition: Transition.rightToLeft,
      );
      Get.to(
        () => QuizDetailsScreen(quiz: quiz),
        transition: Transition.rightToLeft,
      );
      if (isAnswerKeyChanged && isQuizNoAnswerSheet) {
        showCustomSnackbar(
          "Quiz Updated Successfully",
          "All answer sheets have been regraded based on the new answer key.",
          type: "success",
        );
      } else {
        showCustomSnackbar("Quiz updated successfully.", "", type: "success");
      }
    } catch (e) {
      showCustomSnackbar("Failed to Update Quiz", e.toString(), type: "error");
    } finally {
      isLoadingUpdate.value = false; // Hide loading indicator
    }
  }

  /// Deletes multiple quizzes in parallel (max 2 at a time) and shows result
  Future<void> deleteQuizzes(List<String> quizIDs, BuildContext context,
      bool callFromQuizDetailsPage) async {
    final List<String> errorMessages = [];
    final pool = Pool(2); // Limit concurrency to 5
    final List<Future<void>> tasks = [];

    isLoadingDelete.value = true;

    try {
      for (final quizID in quizIDs) {
        final task = pool.withResource(() async {
          try {
            await _quizRepo.deleteQuiz(quizID);
          } catch (e) {
            logger.e("Failed to delete $quizIDs: $e");
            errorMessages.add(e.toString());
          }
        });

        tasks.add(task);
      }

      await Future.wait(tasks);
    } finally {
      await pool.close();
      isLoadingDelete.value = false; // Hide loading indicator
    }

    fetchQuizData();

    if (callFromQuizDetailsPage) {
      Get.offAll(
        () => const HomeScreen(),
        transition: Transition.rightToLeft,
      );
    } else {
      Navigator.pop(Get.context!);
    }

    if (errorMessages.isNotEmpty) {
      showCustomSnackbar(
        "Failed to Delete Quiz${quizIDs.length > 1 ? 'zes' : ''}",
        errorMessages.join('\n'),
        type: "error",
      );
    }

    showCustomSnackbar(
      "Quiz${quizIDs.length > 1 ? 'zes' : ''} deleted successfully.",
      "",
      type: "success",
    );
  }

  /// Uploads an answer scheme from an Excel file and fills the UI answer fields
  Future<void> uploadAnswerScheme(List<TextEditingController> answerControllers,
      int numQuestions, BuildContext context) async {
    try {
      isReadingFile.value = true; // Show loading indicator
      String? filePath = await _fileUploadService.pickFile();
      if (filePath == null) return;

      Map<int, String> extractedAnswers =
          await _fileUploadService.processAnswerScheme(filePath);

      if (extractedAnswers.isNotEmpty) {
        // Populate answer controllers
        for (int i = 0; i < numQuestions; i++) {
          int questionID = i + 1;
          answerControllers[i].text = extractedAnswers[questionID] ?? "";
        }
        Navigator.pop(Get.context!);
        showCustomSnackbar("Answer scheme uploaded successfully.", "",
            type: "success");
      } else {
        showCustomSnackbar("Failed to Upload Answer Scheme",
            "The file must be in Excel Spreadsheet (.xlsx) format and follow the required template.",
            type: "error", duration: 5);
      }
    } finally {
      isReadingFile.value = false; // Show loading indicator
    }
  }

  /// Downloads a sample Excel answer scheme from Firebase Storage
  Future<void> downloadSampleAnswerSheet() async {
    try {
      isDownloading.value = true;
      String filePath =
          "files/Automark Sample Answer Scheme.xlsx";
      String? downloadURL = await _storageRepo.getDownloadURL(filePath);

      if (downloadURL == null) {
        showCustomSnackbar(
            "Download Failed", "Unable to retrieve download URL.",
            type: "error");
        return;
      }

      String? result = await _downloadService.downloadFile(
          downloadURL, "Automark_Sample_Answer_Scheme.xlsx");

      if (result.startsWith("Error:")) {
        showCustomSnackbar(
            "Download Failed", result.replaceFirst("Error: ", ""),
            type: "error");
      } else {
        showDownloadSnackbar(
            result, result.split("${_downloadService.downloadDir.path}/").last);
      }
    } catch (e) {
      showCustomSnackbar("Error Downloading File", e.toString(), type: "error");
    } finally {
      isDownloading.value = false;
    }
  }

  /// Opens a temporary review version of the generated report file
  Future<bool> generateReportReview(
      Uint8List bytes, String fileName, String selectedFormat) async {
    try {
      await saveTempAndOpenFile(
          bytes, fileName.replaceAll('.$selectedFormat', ''), selectedFormat);
      return true;
    } catch (e) {
      showCustomSnackbar("Error Exporting Report", e.toString(), type: "error");
      return false;
    }
  }

  /// Exports a report to the user's download directory
  Future<bool> downloadReport(Uint8List bytes, String fileName) async {
    try {
      String? result = await _downloadService.exportToDownload(bytes, fileName);

      if (result.startsWith("Error:")) {
        showCustomSnackbar(
            "Export Report Failed", result.replaceFirst("Error: ", ""),
            type: "error");
        return false;
      } else {
        showDownloadSnackbar(
            result, result.split("${_downloadService.downloadDir.path}/").last);
        return true;
      }
    } catch (e) {
      showCustomSnackbar("Error Exporting Report", e.toString(), type: "error");
      return false;
    }
  }
}
