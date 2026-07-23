// File: quiz_model.dart
// Model representing a quiz and its answer key, including methods to convert between Firestore data and model objects.

import 'package:automark/src/exceptions/exceptions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Model representing a Quiz with its metadata and answer keys.
class QuizModel {
  // Firestore document ID (nullable)
  final String? quizID;

  // Name of the quiz
  String quizName;

  // Number of questions in the quiz
  int numOfQuestion;

  // Timestamp of when the quiz was created
  final DateTime? createdAt;

  // List of correct answers for each question
  List<AnswerKey> answerKey;

  // Constructor to create a QuizModel instance with quiz data
  QuizModel({
    this.quizID,
    required this.quizName,
    required this.numOfQuestion,
    this.createdAt,
    required this.answerKey,
  });

  // Create a QuizModel instance from Firestore document snapshot
  factory QuizModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      throw const TExceptions("Quiz document data is null."); // Throw exception if no data is found
    }

    return QuizModel(
      quizID: snapshot.id, // Assign Firestore document ID
      quizName: data['quizName'] as String, // Extract quiz name from data
      numOfQuestion: data['numOfQuestion'] as int, // Extract number of questions
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(), // Convert Firestore timestamp to DateTime
      answerKey: (data['answerKey'] as List<dynamic>) // Map the answerKey list from Firestore to AnswerKey objects
          .map((e) => AnswerKey.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Convert QuizModel instance to Firestore-compatible map
  Map<String, dynamic> toMap({bool isUpdate = false}) {
    return {
      'quizName': quizName, // Store quiz name
      'numOfQuestion': numOfQuestion, // Store number of questions
      if (!isUpdate) 'createdAt': FieldValue.serverTimestamp(), // Only generate timestamp for new quizzes
      'answerKey': answerKey.map((e) => e.toMap()).toList(), // Map each AnswerKey to a map for Firestore
    };
  }
}

// Model representing a correct answer key for a specific question in the quiz.
class AnswerKey {
  // ID of the question
  final int ansID;

  // List of correct answers for the question
  List<String> ans;

  // Constructor to create an AnswerKey instance
  AnswerKey({
    required this.ansID,
    required this.ans,
  });

  // Create an AnswerKey instance from Firestore-compatible map
  factory AnswerKey.fromMap(Map<String, dynamic> map) {
    return AnswerKey(
      ansID: map['ansID'] as int, // Extract answer ID
      ans: List<String>.from(map['ans'] as List<dynamic>), // Extract list of correct answers
    );
  }

  // Convert AnswerKey instance to Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'ansID': ansID, // Store answer ID
      'ans': ans, // Store list of correct answers
    };
  }
}
