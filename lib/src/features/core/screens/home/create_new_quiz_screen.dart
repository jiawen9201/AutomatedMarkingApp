// File: create_new_quiz_screen.dart
// Screen for creating a new quiz with a name, number of questions, and answer key.
// Dynamically manages input fields and provides an option to upload an answer scheme file.
// Includes validation, quiz creation logic, and UI helpers for responsive form behavior.

import 'package:automark/src/common_widgets/button/loading_button.dart';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/loading_wrapper_widget.dart';
import 'package:automark/src/common_widgets/overlay/overlay_widget.dart';
import 'package:automark/src/common_widgets/snackbar/snackbar_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/quiz_controller.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/common_widgets/table/quiz_question_answer_table.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CreateNewQuizScreen extends StatefulWidget {
  const CreateNewQuizScreen({super.key});

  @override
  CreateNewQuizScreenState createState() => CreateNewQuizScreenState();
}

class CreateNewQuizScreenState extends State<CreateNewQuizScreen> {
  final controller = Get.find<QuizController>();
  final formKey = GlobalKey<FormState>();
  final TextEditingController quizNameC = TextEditingController();
  final TextEditingController numQuestionsC = TextEditingController();
  int numQuestions = 0;
  List<TextEditingController> answerControllers = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose(); // Cleans up the scroll controller when the widget is disposed.
    super.dispose();
  }

  // Dynamically updates the number of answer input fields based on the entered value.
  // Expands the answerControllers list if more questions are added.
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

  // Finalizes the number of questions and trims the answerControllers list
  // if the user reduces the question count.
  void finalizeQuestionCount() {
    int count = int.tryParse(numQuestionsC.text) ?? 0;
    setState(() {
      if (count < answerControllers.length) {
        answerControllers = answerControllers.sublist(0, count);
      }
    });
  }

  // Constructs a QuizModel from form input and triggers quiz creation via the controller.
  // Validates and transforms answer text into structured AnswerKey objects.
  Future<void> createQuiz() async {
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
      quizName: quizName,
      numOfQuestion: numOfQuestion,
      answerKey: answerKeys,
    );

    await controller.createQuiz(quiz);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: LoadingWrapperWidget(
        loadingStates: [controller.isLoadingCreate],
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(CupertinoIcons.back),
            ),
            title: const Text(createNewQuiz),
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
                      hintText: quizTitle,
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
                        hintText: numberOfQuestions,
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
                    isLoading: controller.isLoadingCreate,
                    text: create,
                    icon: Icons.create_new_folder,
                    formKey: formKey,
                    onValidationFailed: () => showCustomSnackbar(
                        "Create New Quiz Form Error",
                        "Please provide the quiz title, number of questions, and ensure each question has an answer key.",
                        type: "error"),
                    onPressed: () async {
                      await createQuiz();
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

  // Displays a dialog for uploading an answer key file.
  // Allows downloading a sample format and selecting a local file for parsing.
  void _showUploadFileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LoadingWrapperWidget(
        loadingStates: [controller.isReadingFile, controller.isDownloading],
        child: CustomDialog(
          title: uploadAnswerScheme,
          iconWidget: const Icon(
            CupertinoIcons.arrow_up_doc_fill,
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
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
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
