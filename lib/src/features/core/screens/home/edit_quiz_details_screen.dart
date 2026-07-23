// File: edit_quiz_details_screen.dart
// Allows users to edit an existing quiz’s title, number of questions, and answer keys.
// Users can also upload a new answer scheme or save updates to the quiz.
// Prevents editing the number of questions if answer sheets already exist.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/overlay/overlay_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/answer_sheet_controller.dart';
import 'package:automark/src/features/core/controllers/quiz_controller.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/common_widgets/table/quiz_question_answer_table.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class EditQuizDetailsScreen extends StatefulWidget {
  final QuizModel quiz;

  const EditQuizDetailsScreen({super.key, required this.quiz});

  @override
  EditQuizDetailsScreenState createState() => EditQuizDetailsScreenState();
}

class EditQuizDetailsScreenState extends State<EditQuizDetailsScreen> {
  final controller = Get.find<QuizController>();
  late final AnswerSheetController controller2;
  final formKey = GlobalKey<FormState>();
  late TextEditingController quizNameC;
  late TextEditingController numQuestionsC;
  int numQuestions = 0;
  List<TextEditingController> answerControllers = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose(); // Disposes scroll controller and other resources when the widget is removed from the widget tree.
    super.dispose();
  }

  // Initializes controllers and preloads quiz details (title, question count, answer keys) for editing.
  @override
  void initState() {
    super.initState();
    controller2 = Get.put(AnswerSheetController(widget.quiz.quizID!));
    quizNameC = TextEditingController(text: widget.quiz.quizName);
    numQuestionsC =
        TextEditingController(text: widget.quiz.numOfQuestion.toString());
    numQuestions = widget.quiz.numOfQuestion;
    answerControllers = widget.quiz.answerKey
        .map((answer) => TextEditingController(
            text: answer.ans.isNotEmpty ? answer.ans.join(', ') : ''))
        .toList();
  }

  // Dynamically updates the number of answer input fields when the number of questions changes.
  void updateQuestionCount(String value) {
    int count = int.tryParse(value) ?? 0;

    if (count == numQuestions) return; // Avoid unnecessary updates

    setState(() {
      if (count > answerControllers.length) {
        // Add new controllers while keeping existing ones
        answerControllers.addAll(
          List.generate(
              count - answerControllers.length, (_) => TextEditingController()),
        );
      }
      // Don't remove controllers immediately to prevent losing data while typing
      numQuestions = count;
    });
  }

  // Finalizes the number of questions after input loses focus.
  // Trims any extra answer controllers that exceed the entered count.
  void finalizeQuestionCount() {
    int count = int.tryParse(numQuestionsC.text) ?? 0;
    setState(() {
      if (count < answerControllers.length) {
        answerControllers = answerControllers.sublist(0, count);
      }
    });
  }

  // Checks if the quiz title or question count has been modified.
  bool isQuizInfoChanged() {
    final String currentName = quizNameC.text.trim();
    final int currentNumQuestions = int.tryParse(numQuestionsC.text) ?? 0;

    return currentName != widget.quiz.quizName ||
        currentNumQuestions != widget.quiz.numOfQuestion;
  }

  // Checks if any answer keys have changed compared to the original values.
  bool isAnswerKeyChanged() {
    final int currentNumQuestions = int.tryParse(numQuestionsC.text) ?? 0;

    for (int i = 0; i < currentNumQuestions; i++) {
      final List<String> currentAnswers = answerControllers[i]
          .text
          .replaceAll('，', ',')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final List<String> originalAnswers = (i < widget.quiz.answerKey.length)
          ? widget.quiz.answerKey[i].ans
          : [];

      if (currentAnswers.length != originalAnswers.length ||
          !_listsEqual(currentAnswers, originalAnswers)) {
        return true;
      }
    }

    return false;
  }

  // Helper function to compare two lists of strings for exact order and content.
  bool _listsEqual(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // Constructs a new QuizModel with the updated data and triggers the controller’s update method.
  Future<void> updateQuiz() async {
    final String quizName = quizNameC.text.trim();
    final int numOfQuestion = int.tryParse(numQuestionsC.text) ?? 0;

    final List<AnswerKey> answerKeys = List.generate(
      numQuestions,
      (index) {
        List<String> answers = answerControllers[index]
            .text
            .replaceAll('，', ',') // Replace Chinese comma with English comma
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        return AnswerKey(ansID: index + 1, ans: answers);
      },
    );

    final quiz = QuizModel(
        quizID: widget.quiz.quizID,
        quizName: quizName,
        numOfQuestion: numOfQuestion,
        answerKey: answerKeys,
        createdAt: widget.quiz.createdAt);

    await controller.updateQuiz(quiz, isAnswerKeyChanged(),
        controller2.getAnswerSheetData()!.isNotEmpty);
  }

  // Builds the quiz editing form UI, including title, number of questions,
  // answer key fields, upload button, and save functionality.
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
              icon: const Icon(CupertinoIcons.back),
            ),
            title: const Text(editQuizDetails),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(defaultSize),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: quizNameC,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter quiz title';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: quizTitle,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus && numQuestionsC.text.isNotEmpty) {
                        finalizeQuestionCount();
                      }
                    },
                    child: TextFormField(
                      controller: numQuestionsC,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      enabled: !(controller2.getAnswerSheetData()?.isNotEmpty ??
                          true),
                      validator: (value) {
                        final numValue = int.tryParse(value ?? '');
                        if (numValue == null) {
                          return 'Please enter number of questions';
                        }
                        if (numValue <= 0) {
                          return 'Number of questions must be > 0';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: numberOfQuestions,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          int numValue = int.tryParse(value) ?? 0;
                          if (numValue > 100) {
                            numQuestionsC.text =
                                "100"; // Auto-corrects to max allowed
                            numQuestionsC.selection =
                                TextSelection.fromPosition(
                              TextPosition(offset: numQuestionsC.text.length),
                            );
                          }
                          updateQuestionCount(numQuestionsC.text);
                        }
                      },
                      onEditingComplete: () {
                        if (numQuestionsC.text.isNotEmpty) {
                          finalizeQuestionCount();
                        }
                        FocusScope.of(context).unfocus();
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (numQuestions > 0)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          answerKey,
                          style: TextStyle(
                            fontSize: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.fontSize,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(
                          height: 25, // Set button height
                          child: OutlinedButton(
                            onPressed: () {
                              FocusScope.of(context).requestFocus(FocusNode());
                              _showUploadFileDialog(context);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 5),
                              textStyle: Theme.of(context).textTheme.labelSmall,
                            ),
                            child: const Text(uploadAnswerScheme),
                          ),
                        ),
                      ],
                    ),
                  if (numQuestions > 0) const SizedBox(height: 10),
                  if (numQuestions > 0)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: 395),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).colorScheme.inverseSurface,
                            width: 1.0,
                          ),
                        ),
                        child: QuizQuestionAnswerTable(
                            numQuestions: numQuestions,
                            answerControllers: answerControllers),
                      ),
                    ),
                  if (numQuestions > 0)
                    const SizedBox(
                      height: 10,
                    ),
                  if (numQuestions > 0)
                    Row(
                      children: [
                        Icon(Icons.info,
                            size:
                                Theme.of(context).textTheme.bodyLarge!.fontSize,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(width: 7.5),
                        Expanded(
                          child: Text(
                            instructionForMultipleAnswersPerQuestion,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  if (numQuestions > 0) const SizedBox(height: 20),
                  LoadingButton(
                    isLoading: controller.isLoadingUpdate,
                    text: save,
                    icon: Icons.save,
                    formKey: formKey,
                    onValidationFailed: () => showCustomSnackbar(
                      "Edit Quiz Details Form Error",
                      "Please provide the quiz title, number of questions, and ensure each question has an answer key.",
                      type: "error",
                    ),
                    onPressed: () async {
                      if (!isQuizInfoChanged() && !isAnswerKeyChanged()) {
                        showCustomSnackbar(
                            "No Changes", "You haven't made any changes.");
                        return;
                      }

                      await updateQuiz();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Displays a dialog that lets users upload a sample answer sheet or download a template.
  void _showUploadFileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isReadingFile, controller.isDownloading],
        child: CustomDialog(
          title: uploadAnswerScheme,
          iconWidget: const Icon(
            Icons.upload_file_rounded,
            size: 80,
            color: AppColors.mainGreenColor,
          ),
          contentWidget: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(uploadFileSubtitle, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color),
                  children: [
                    const TextSpan(text: "$click "),
                    TextSpan(
                      text: here,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        color: AppColors.mainRedColor,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () async {
                          OverlayHelper.showOverlay(context);
                          await controller.downloadSampleAnswerSheet();
                          OverlayHelper.removeOverlay();
                        },
                    ),
                    const TextSpan(text: " $uploadFileSubtitle2"),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            LoadingButton(
              isLoading: controller.isReadingFile,
              text: chooseAFile,
              expand: false,
              onPressed: () async {
                await controller.uploadAnswerScheme(
                    answerControllers, numQuestions, context);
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
