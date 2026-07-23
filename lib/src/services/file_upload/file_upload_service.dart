// File: file_upload_service.dart
// This file defines a service for selecting and processing XLSX files
// that contain answer schemes. It uses file picker for selection and
// flutter_excel for reading Excel content into structured data.

import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_excel/excel.dart';

class FileUploadService {
  /// Opens a file picker dialog to allow the user to select an `.xlsx` file.
  /// Returns the selected file path, or null if no file was selected.
  Future<String?> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom, // Restrict file selection to specific types
      allowedExtensions: ['xlsx'], // Only allow XLSX files
    );

    return result?.files.single.path; // Return the file path if selected
  }

  /// Processes an uploaded XLSX file and extracts the answer scheme.
  /// Returns a map where the key is the question number and the value is a comma-separated string of accepted answers for that question.
  Future<Map<int, String>> processAnswerScheme(
      String filePath) async {
    try {
      var bytes = File(filePath).readAsBytesSync(); // Read file bytes
      var excel = Excel.decodeBytes(bytes); // Decode XLSX file

      Map<int, String> extractedAnswers = {}; // Question number -> Answer(s)

      // Iterate through all sheets (tables) in the Excel file
      for (var table in excel.tables.keys) {
        for (var row in excel.tables[table]!.rows) {
          if (row.isEmpty || row.length < 2) continue; // Skip empty or invalid rows

          // Extract the question number from the first column
          var questionCell = row[0]?.value;
          String questionText = questionCell?.toString().trim() ?? "";

          int? questionNumber = int.tryParse(questionText);
          if (questionNumber == null || questionNumber < 1) continue; // Skip invalid question numbers

          // Extract answers from the remaining columns
          List<String> answers = row
              .skip(1) // Skip question number column
              .map((cell) => cell?.value?.toString().trim() ?? "")
              .where((ans) => ans.isNotEmpty) // Remove empty answers
              .toList();

          // Store answers as a comma-separated string
          extractedAnswers[questionNumber] = answers.join(', ');
        }
      }

      return extractedAnswers;
    } catch (e) {
      return {}; // Return empty map if an error occurs
    }
  }
}
