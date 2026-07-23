import 'package:automark/src/features/core/models/answer_sheet_model.dart';

// Model representing a report for a quiz, including quiz name, student results, and creation date.
class ReportModel {
  // The name of the quiz.
  final String quizName;

  // A list of AnswerSheetModel objects, representing the results of each student.
  final List<AnswerSheetModel> studentResults;

  // The date and time when the report was created.
  final DateTime createdAt;

  // Constructor to initialize a report with quiz name, student results, and an optional creation date.
  // If no creation date is provided, it defaults to the current date and time.
  ReportModel({
    required this.quizName,
    required this.studentResults,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now(); // Default to now if not provided

  // Converts the ReportModel object to a map for easy serialization.
  Map<String, dynamic> toMap() {
    return {
      'quizName': quizName, // Store the quiz name
      'studentResults': studentResults.map((result) => result.toMap()).toList(), // Convert student results to a list of maps
      'createdAt': createdAt.toIso8601String(), // Convert createdAt to ISO 8601 string format
    };
  }
}
