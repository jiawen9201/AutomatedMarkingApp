// File: quiz_question_answer_display_table.dart
// Widget that displays a non-editable scrollable table of quiz answer keys.
// Shows question numbers and their corresponding correct answers.
// Used to present answer keys in quiz detail or result review screens.

import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_helper_utils/flutter_helper_utils.dart';

// Displays a read-only table of question numbers and corresponding answer keys.
class QuizQuestionAnswerDisplayTable extends StatefulWidget {
  const QuizQuestionAnswerDisplayTable({
    super.key,
    required this.numQuestions,
    required this.answerKeys,
  });

  final int numQuestions;
  final List<AnswerKey> answerKeys;
  @override
  State<QuizQuestionAnswerDisplayTable> createState() =>
      _QuizQuestionAnswerDisplayTableState();
}

class _QuizQuestionAnswerDisplayTableState
    extends State<QuizQuestionAnswerDisplayTable> {
  final ScrollController _scrollController = ScrollController();

  // Disposes the scroll controller to prevent memory leaks.
  @override
  void dispose() {
    _scrollController.dispose(); // Clean up
    super.dispose();
  }

  // Builds the full scrollable answer key table with headers and alternating row colors.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Table Header
        Row(
          children: [
            _buildHeaderCell(context, number, 50),
            Expanded(child: _buildHeaderCell(context, answers)),
          ],
        ),
        // Table Rows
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
                        _buildCell(context, "${index + 1}", 50, index,
                            Alignment.center),
                        Expanded(
                          child: _buildCell(
                              context,
                              widget.answerKeys[index].ans.join(", "),
                              null,
                              index),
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

  // Builds a header cell with centered bold text and styled background.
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

  // Builds a content cell with optional width, alignment, and alternating row colors.
  Widget _buildCell(BuildContext context, String text,
      [double? width, int? index, Alignment? alignment]) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
      alignment: alignment.isNotNull ? alignment : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: index != null && index.isEven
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
}
