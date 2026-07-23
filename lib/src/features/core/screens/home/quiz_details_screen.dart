// File: quiz_details_screen.dart
// Displays detailed information for a selected quiz.
// Shows quiz name, number of questions, and answer key table.
// Allows navigation to edit the quiz or delete the quiz with confirmation dialog.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/quiz_controller.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/features/core/screens/home/edit_quiz_details_screen.dart';
import 'package:automark/src/common_widgets/table/quiz_question_answer_display_table.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';
import 'package:intl/intl.dart';

class QuizDetailsScreen extends StatefulWidget {
  final QuizModel quiz;

  const QuizDetailsScreen({super.key, required this.quiz});

  @override
  QuizDetailsScreenState createState() => QuizDetailsScreenState();
}

class QuizDetailsScreenState extends State<QuizDetailsScreen> {
  final controller = Get.find<QuizController>();
  final ScrollController _scrollController = ScrollController();

  // Disposes the scroll controller to free up resources.
  @override
  void dispose() {
    _scrollController.dispose(); // Clean up
    super.dispose();
  }

  // Builds the UI for displaying quiz details including name, question count,
  // answer key table, delete button, and creation date.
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
          title: const Text(quizDetails),
          centerTitle: true,
          actions: [
            Padding(
              padding:
                  const EdgeInsets.only(right: 8.0), // Adjust space as needed
              child: IconButton(
                onPressed: () {
                  Get.to(
                    EditQuizDetailsScreen(quiz: widget.quiz),
                    transition: Transition.rightToLeft,
                  );
                },
                icon: const Icon(Icons.edit),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(defaultSize),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(quizTitle,
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 5),
                  Text(
                    widget.quiz.quizName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(numberOfQuestions,
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 5),
                  Text(
                    widget.quiz.numOfQuestion.toString(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(answerKey, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.inverseSurface,
                      width: 1.0,
                    ),
                  ),
                  child: QuizQuestionAnswerDisplayTable(
                      numQuestions: widget.quiz.numOfQuestion,
                      answerKeys: widget.quiz.answerKey),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _showDeleteQuizDialog(context);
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
                      Text(deleteQuiz),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Text(
                  "$created ${DateFormat('yyyy-MM-dd HH:mm').format(widget.quiz.createdAt!)}",
                ),
              ), // Show date
            ],
          ),
        ),
      ),
    );
  }

  // Opens a confirmation dialog to delete the current quiz.
  // Handles deletion and displays loading and success/error feedback.
  void _showDeleteQuizDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isLoadingDelete],
        child: CustomDialog(
          title: deleteQuiz,
          iconWidget: const Icon(
            Icons.delete_forever,
            size: 80,
            color: AppColors.mainRedColor,
          ),
          contentWidget: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color),
              children: [
                const TextSpan(text: deleteQuizSubtitle),
                TextSpan(
                  text: widget.quiz.quizName,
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
              onPressed: () async {
                await controller
                    .deleteQuizzes([widget.quiz.quizID!], context, true);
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
