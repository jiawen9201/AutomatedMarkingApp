// File: quiz_question_answer_table.dart
// Widget that displays a scrollable and editable quiz answer table.
// Allows input of multiple answers per question using TextFormFields with validation.
// Used when creating or editing quiz answer keys in the UI.

import 'package:automark/src/constants/text_strings.dart';
import 'package:flutter/material.dart';

class QuizQuestionAnswerTable extends StatefulWidget {
  const QuizQuestionAnswerTable({
    super.key,
    required this.numQuestions,
    required this.answerControllers,
  });

  final int numQuestions;
  final List<TextEditingController> answerControllers;

  @override
  State<QuizQuestionAnswerTable> createState() =>
      _QuizQuestionAnswerTableState();
}

class _QuizQuestionAnswerTableState extends State<QuizQuestionAnswerTable> {
  final ScrollController _scrollController = ScrollController();

  // Disposes the scroll controller to prevent memory leaks.
  @override
  void dispose() {
    _scrollController.dispose(); // Clean up
    super.dispose();
  }

  // Builds the quiz question answer input table with headers and editable fields.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildHeaderCell(context, number, 50),
            Expanded(child: _buildHeaderCell(context, answers)),
          ],
        ),
        Expanded(
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            thickness: 6,
            radius: Radius.circular(10),
            interactive: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.vertical,
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.numQuestions,
                itemBuilder: (context, index) {
                  return IntrinsicHeight(
                    child: Row(
                      children: [
                        _buildCell(context, "${index + 1}", 50, index),
                        Expanded(
                          child: _buildEditableCell(
                              context, widget.answerControllers[index], index),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Builds a header cell with optional width and styled background.
  Widget _buildHeaderCell(BuildContext context, String text, [double? width]) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.8),
        border: Border.all(
          color: Theme.of(context).colorScheme.inverseSurface,
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
          color: Theme.of(context).colorScheme.onSecondary,
        ),
      ),
    );
  }

  // Builds a non-editable numbered cell with alternating background color.
  Widget _buildCell(
      BuildContext context, String text, double width, int index) {
    return Container(
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: index.isEven
            ? Theme.of(context).colorScheme.surfaceContainerHighest
            : Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).colorScheme.inverseSurface,
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Builds an editable cell with validation for comma-separated answers.
  Widget _buildEditableCell(
      BuildContext context, TextEditingController controller, int index) {
    return Container(
      decoration: BoxDecoration(
        color: index.isEven
            ? Theme.of(context).colorScheme.surfaceContainerHighest
            : Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).colorScheme.inverseSurface,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: TextFormField(
          controller: controller,
          validator: (value) {
            if (controller.text.trim().isEmpty) {
              return "Answer ${index + 1} cannot be empty";
            }
            List<String> answers = value!
                .replaceAll(
                    '，', ',') // Replace Chinese comma with English comma
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            if (answers.isEmpty) {
              return "Enter at least one answer";
            }
            return null;
          },
          style: TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
          ),
          decoration: InputDecoration(
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7.5),
                borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.inverseSurface)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7.5),
                borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.inverseSurface)),
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
          ),
        ),
      ),
    );
  }
}
