// File: marked_sheet_screen.dart
// Displays a detailed view of a marked answer sheet including student name, score, annotated answers, and timestamp.
// Allows toggling answer visibility, editing the sheet, or deleting it with confirmation.

import 'package:automark/src/common_widgets/answer_sheet/annotated_answer_sheet.dart';
import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/answer_sheet_controller.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/edit_marked_sheet_details_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MarkedSheetScreen extends StatefulWidget {
  final QuizModel quiz;
  final AnswerSheetModel answerSheet;

  const MarkedSheetScreen(
      {super.key, required this.quiz, required this.answerSheet});

  @override
  MarkedSheetScreenState createState() => MarkedSheetScreenState();
}

class MarkedSheetScreenState extends State<MarkedSheetScreen> {
  late final AnswerSheetController controller;
  bool _showAnswers = true;

  // Initializes the AnswerSheetController with the current quiz ID.
  @override
  void initState() {
    super.initState();
    controller = Get.put(AnswerSheetController(widget.quiz.quizID!));
  }

  // Builds the marked sheet screen UI including student info,
  // answer visualization, toggle switch, and delete button.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(CupertinoIcons.back),
          ),
          title: const Text(answerSheetDetails),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                onPressed: () {
                  Get.to(
                    EditMarkedSheetDetailsScreen(
                      quiz: widget.quiz,
                      answerSheet: widget.answerSheet,
                    ),
                    transition: Transition.rightToLeft,
                  );
                },
                icon: const Icon(CupertinoIcons.pencil_outline),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(defaultSize),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$name: ${widget.answerSheet.studentName}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                "$marks: ${widget.answerSheet.marks}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text("Show Answers",
                      style: Theme.of(context).textTheme.bodySmall),
                  SizedBox(
                    width: 5,
                  ),
                  SizedBox(
                    width: 30,
                    height: 35,
                    child: Transform.scale(
                      scale: 0.5,
                      child: Switch(
                        value: _showAnswers,
                        onChanged: (value) {
                          setState(() {
                            _showAnswers = value;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              AnnotatedAnswerSheet(
                imageUrl: widget.answerSheet.sheetImage,
                answers: widget.answerSheet.answers,
                answerKey: widget.quiz.answerKey,
                showAnswer: _showAnswers,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _showDeleteAnswerSheetDialog(
                        context, widget.answerSheet.studentName);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainRedColor,
                    side: const BorderSide(color: AppColors.mainRedColor),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.delete),
                      SizedBox(width: 8),
                      Text(deleteAnswerSheet),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Text(
                  "$marked ${DateFormat('yyyy-MM-dd HH:mm').format(widget.answerSheet.createdAt!)}",
                ),
              ), // Show date
            ],
          ),
        ),
      ),
    );
  }

  // Displays a confirmation dialog before deleting the marked answer sheet.
  void _showDeleteAnswerSheetDialog(BuildContext context, String name_) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isLoadingDelete],
        child: CustomDialog(
          title: deleteAnswerSheet,
          iconWidget: const Icon(
            Icons.delete_forever,
            size: 80,
            color: AppColors.mainRedColor,
          ),
          contentWidget: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              children: [
                const TextSpan(text: deleteAnswerSheetSubtitle),
                TextSpan(
                  text: name_,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const TextSpan(text: "$questionMark $thisActionCannotBeUndone"),
              ],
            ),
          ),
          actions: [
            LoadingButton(
              isLoading: controller.isLoadingDelete,
              text: delete,
              expand: false,
              onPressed: () async {
                await controller.deleteAnswerSheets(widget.quiz.quizID!,
                    [widget.answerSheet.sheetID!], context, true);
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainRedColor,
                side: const BorderSide(color: AppColors.mainRedColor),
              ),
              child: const Text(cancel),
            ),
          ],
        ),
      ),
    );
  }
}
