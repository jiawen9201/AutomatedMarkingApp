// File: answer_sheet_model.dart
// Model representing a student's answer sheet submission, including name, answers, bounding boxes, and correctness status.
// Provides methods to convert between Firestore data and Dart model objects.

import 'package:automark/src/exceptions/exceptions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Model representing a student's answer sheet submission, including answers, marks, and image path.
class AnswerSheetModel {
  // Firestore document ID (nullable)
  final String? sheetID;

  // Student's name
  String studentName;

  // Number of answers submitted
  int numOfAnswer;

  // Total marks obtained
  int marks;

  // Path or URL to the answer sheet image
  String sheetImage;

  // Submission timestamp
  final DateTime? createdAt;

  // List of student's answers
  List<Answer> answers;

  // Create AnswerSheetModel with answer details
  AnswerSheetModel({
    this.sheetID,
    required this.studentName,
    required this.numOfAnswer,
    required this.marks,
    required this.sheetImage,
    this.createdAt,
    required this.answers,
  });

  // Convert Firestore document snapshot to AnswerSheetModel
  factory AnswerSheetModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      throw const TExceptions(
          "Answer sheet document data is null."); // Handle case where no data is found
    }

    return AnswerSheetModel(
      sheetID: snapshot.id, // Assign Firestore document ID
      studentName:
          data['studentName'] as String, // Extract student's name from data
      numOfAnswer: data['numOfAnswer'] as int, // Extract number of answers
      marks: data['marks'] as int, // Extract marks from data
      sheetImage:
          data['sheetImage'] as String, // Extract sheet image path from data
      createdAt: (data['createdAt'] as Timestamp?)
          ?.toDate(), // Convert Firestore timestamp to DateTime
      answers: (data['answers'] as List<
              dynamic>) // Map the answers list from Firestore to Answer objects
          .map((e) => Answer.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Convert AnswerSheetModel to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'studentName': studentName, // Store student's name
      'numOfAnswer': numOfAnswer, // Store number of answers
      'marks': marks, // Store the marks obtained
      'sheetImage': sheetImage, // Store image URL/path of the answer sheet
      'createdAt': FieldValue
          .serverTimestamp(), // Auto-generate timestamp for submission time
      'answers': answers
          .map((e) => e.toMap())
          .toList(), // Map each Answer object to a map
    };
  }

  // Create a copy with updated fields
  AnswerSheetModel copyWith({
    String? studentName,
    int? numOfAnswer,
    int? marks,
    String? sheetImage,
    DateTime? createdAt,
    List<Answer>? answers,
  }) {
    return AnswerSheetModel(
      sheetID: sheetID,
      studentName: studentName ?? this.studentName,
      numOfAnswer: numOfAnswer ?? this.numOfAnswer,
      marks: marks ?? this.marks,
      sheetImage: sheetImage ?? this.sheetImage,
      createdAt: createdAt ?? this.createdAt,
      answers: answers ?? this.answers,
    );
  }
}

// Model representing an individual answer in the answer sheet
class Answer {
  // Question ID
  final int ansID;

  // Student's submitted answer
  String ans;

  // Whether the answer is correct
  bool correct;

  // Bounding box for OCR area (nullable)
  BoundingBox? bbx;

  // Whether the answer was manually marked correct
  bool? forceCorrect;

  // Create Answer object
  Answer({
    required this.ansID,
    required this.ans,
    required this.correct,
    this.bbx,
    this.forceCorrect,
  });

  // Convert map to Answer object
  factory Answer.fromMap(Map<String, dynamic> map) {
    return Answer(
      ansID: map['ansID'] as int, // Extract answer ID
      ans: map['ans'] as String, // Extract submitted answer
      correct: map['correct'] as bool, // Extract correctness status
      bbx: (map.containsKey('bbx') && map['bbx'] != null)
          ? BoundingBox.fromMap(map['bbx'] as Map<String, dynamic>)
          : null,
      forceCorrect:
          map.containsKey('forceCorrect') && map['forceCorrect'] != null
              ? map['forceCorrect'] as bool
              : null,
    );
  }

  // Convert Answer object to map
  Map<String, dynamic> toMap() {
    final result = {
      'ansID': ansID, // Store the answer ID
      'ans': ans, // Store the submitted answer
      'correct': correct, // Store whether the answer is correct or not
    };

    if (bbx != null) {
      result['bbx'] = bbx!.toMap();
    }

    if (forceCorrect != null) {
      result['forceCorrect'] = forceCorrect!;
    }

    return result;
  }

  // Create a copy with updated fields
  Answer copyWith({
    String? ans,
    bool? correct,
    BoundingBox? bbx,
    bool? forceCorrect,
  }) {
    return Answer(
      ansID: ansID,
      ans: ans ?? this.ans,
      correct: correct ?? this.correct,
      bbx: bbx ?? this.bbx,
      forceCorrect: forceCorrect ?? this.forceCorrect,
    );
  }
}

// Model representing a bounding box around a recognized answer (normalized coordinates)
class BoundingBox {
  double top; // Top Y-coordinate (0 to 1)
  double bottom; // Bottom Y-coordinate (0 to 1)
  double left; // Left X-coordinate (0 to 1)
  double right; // Right X-coordinate (0 to 1)

  // Create BoundingBox object
  BoundingBox({
    required this.top,
    required this.bottom,
    required this.left,
    required this.right,
  });

  // Convert map to BoundingBox object
  factory BoundingBox.fromMap(Map<String, dynamic> map) {
    return BoundingBox(
      top: (map['top'] as num).toDouble(),
      bottom: (map['bottom'] as num).toDouble(),
      left: (map['left'] as num).toDouble(),
      right: (map['right'] as num).toDouble(),
    );
  }

  // Convert BoundingBox to map
  Map<String, dynamic> toMap() {
    return {
      'top': top,
      'bottom': bottom,
      'left': left,
      'right': right,
    };
  }

  // Clone bounding box
  BoundingBox copy() => BoundingBox(
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      );
}
