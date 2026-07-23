// File: edit_marked_sheet_details_screen.dart
// Provides an editable view of a marked answer sheet, allowing changes to student name, answers, correctness, and bounding boxes.
// Automatically recalculates correctness and marks based on updated answers or forced corrections.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/common_widgets/table/answer_sheet_table.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/answer_sheet_controller.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/bounding_box_editor_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditMarkedSheetDetailsScreen extends StatefulWidget {
  final QuizModel quiz;
  final AnswerSheetModel answerSheet;
  const EditMarkedSheetDetailsScreen(
      {super.key, required this.quiz, required this.answerSheet});

  @override
  State<EditMarkedSheetDetailsScreen> createState() =>
      _EditMarkedSheetDetailsScreenState();
}

class _EditMarkedSheetDetailsScreenState
    extends State<EditMarkedSheetDetailsScreen> {
  late final AnswerSheetController controller;
  final formKey = GlobalKey<FormState>();
  late final TextEditingController studentNameC;
  late final TextEditingController marksC;
  List<TextEditingController> answerControllers = [];
  late AnswerSheetModel localCopy;

  // Initializes the controller, text fields, and creates a local deep copy of the answer sheet for safe editing.
  @override
  void initState() {
    super.initState();
    controller = Get.put(AnswerSheetController(widget.quiz.quizID!));
    studentNameC = TextEditingController(text: widget.answerSheet.studentName);
    marksC = TextEditingController(text: widget.answerSheet.marks.toString());
    // Make a deep copy of answerSheet to edit locally
    localCopy = widget.answerSheet.copyWith(
      answers: widget.answerSheet.answers
          .map((answer) => answer.copyWith())
          .toList(),
    );
    // Initialize controllers from localCopy answers
    answerControllers = localCopy.answers
        .map((answer) => TextEditingController(text: answer.ans))
        .toList();
  }

  // Updates each answer's correctness by comparing with the answer key.
  // Then updates the total marks based on answers that are correct or forced correct.
  void _recomputeCorrectnessAndMarks() {
    final updatedAnswers = <Answer>[];

    for (int i = 0; i < localCopy.answers.length; i++) {
      final original = localCopy.answers[i];
      final rawAns = answerControllers[i].text.trim().toLowerCase();

      // Get the answer key entry for this question (assuming ansID is 1-based index)
      final keyEntry = widget.quiz.answerKey[original.ansID - 1];

      // Compute correctness by checking if rawAns is in the list of correct answers
      final isActuallyCorrect =
          keyEntry.ans.map((e) => e.trim().toLowerCase()).contains(rawAns);

      updatedAnswers.add(original.copyWith(
        ans: answerControllers[i].text.trim(),
        correct: isActuallyCorrect,
        forceCorrect: original.forceCorrect,
      ));
    }

    setState(() {
      // marks count: answers that are correct OR forceCorrected count as correct
      final totalMarks = updatedAnswers
          .where((a) => a.correct || (a.forceCorrect ?? false))
          .length;

      localCopy = localCopy.copyWith(
        answers: updatedAnswers,
        marks: totalMarks,
      );
      marksC.text = totalMarks.toString();
    });
  }

  // Triggered when an answer is changed.
  // Updates the local controller text and recomputes correctness and marks.
  void _onAnswerChanged(int index, String newAnswer) {
    answerControllers[index].text = newAnswer;
    _recomputeCorrectnessAndMarks();
  }

  // Updates the forceCorrect value of an answer and recalculates total marks accordingly.
  void _onForceCorrectChanged(int index, bool newValue) {
    setState(() {
      final updatedAnswers = [...localCopy.answers];
      final old = updatedAnswers[index];
      updatedAnswers[index] = old.copyWith(forceCorrect: newValue);

      // Calculate marks: count answers as correct if original correct OR forced correct
      final totalMarks = updatedAnswers
          .where((a) => a.correct || (a.forceCorrect ?? false))
          .length;

      localCopy = localCopy.copyWith(
        answers: updatedAnswers,
        marks: totalMarks,
      );

      marksC.text = totalMarks.toString();
    });
  }

  // Opens a dialog to edit the bounding box (bbx) of the selected answer using the original image.
  _onEditBoundingBox(int index) async {
    final existingBoxOrNull = localCopy.answers[index].bbx;

    showDialog<BoundingBox>(
      context: context,
      builder: (_) => BoundingBoxEditorDialog(
        index: index,
        initialBox: existingBoxOrNull,
        imageUrl: localCopy.sheetImage,
        onSave: (newBox) {
          setState(() {
            localCopy.answers[index].bbx = newBox;
          });
        },
      ),
    );
  }

  // Builds the full edit form including student name, marks, editable answer table, and save button.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: LoadingWrapperWidget(
        loadingStates: [controller.isLoadingUpdate],
        child: Scaffold(
            appBar: AppBar(
                leading: IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(CupertinoIcons.back)),
                title: const Text(editAnswerSheetDetails),
                centerTitle: true),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(defaultSize),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: studentNameC,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter student name';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: name,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: marksC,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: marks,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: 450),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).colorScheme.inverseSurface,
                            width: 1.0,
                          ),
                        ),
                        child: AnswerSheetTable(
                          answerSheet: localCopy,
                          answerKey: widget.quiz.answerKey,
                          answerControllers: answerControllers,
                          onAnswerChanged: _onAnswerChanged,
                          onForceCorrectChanged:
                              _onForceCorrectChanged,
                          onEditBoundingBox: _onEditBoundingBox,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    LoadingButton(
                      isLoading: controller.isLoadingUpdate,
                      text: save,
                      icon: Icons.save,
                      formKey: formKey,
                      onValidationFailed: () => showCustomSnackbar(
                        "Edit Answer Sheet Details Form Error",
                        "Please provide the name, and each question's answer and position.",
                        type: "error",
                      ),
                      // Handles form submission:
                      // Compares the local edited copy with the original to detect changes.
                      // If changes exist, calls controller to update Firestore.
                      // Otherwise, notifies the user that no changes were made.
                      onPressed: () async {
                        // Compare student name and marks
                        final isSameName = studentNameC.text.trim() ==
                            widget.answerSheet.studentName.trim();
                        final isSameMarks =
                            localCopy.marks == widget.answerSheet.marks;

                        // Compare each answer's text, correctness, forceCorrect, and bbx
                        final answersUnchanged = localCopy.answers.length ==
                                widget.answerSheet.answers.length &&
                            List.generate(localCopy.answers.length, (i) {
                              final current = localCopy.answers[i];
                              final original = widget.answerSheet.answers[i];
                              return current.ans.trim().toLowerCase() ==
                                      original.ans.trim().toLowerCase() &&
                                  (current.correct == original.correct) &&
                                  (current.forceCorrect ?? false) ==
                                      (original.forceCorrect ?? false) &&
                                  current.bbx == original.bbx;
                            }).every((x) => x);

                        if (isSameName && isSameMarks && answersUnchanged) {
                          showCustomSnackbar(
                              "No Changes", "You haven't made any changes.");
                          return;
                        }
                        await controller.updateAnswerSheet(
                            localCopy.copyWith(
                              studentName: studentNameC.text.trim(),
                            ),
                            widget.quiz);
                      },
                    )
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
