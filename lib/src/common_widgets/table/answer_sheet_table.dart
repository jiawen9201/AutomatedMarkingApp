// File: answer_sheet_table.dart
// Widget that displays an editable and scroll-synchronized answer sheet table.
// Shows correct answers, student answers, bounding box editing, and force-correct toggles.
// Used to review and adjust OCR-marked answer sheets in the UI.

import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:flutter/material.dart';

// Displays an interactive answer sheet table with synchronized scrolling.
// Supports editing answers, bounding boxes, and toggling force-correct flags.
class AnswerSheetTable extends StatefulWidget {
  final AnswerSheetModel answerSheet;
  final List<AnswerKey> answerKey;
  final List<TextEditingController> answerControllers;
  final void Function(int index) onEditBoundingBox;
  final void Function(int index, String newAnswer) onAnswerChanged;
  final void Function(int index, bool newValue) onForceCorrectChanged;

  const AnswerSheetTable({
    super.key,
    required this.answerSheet,
    required this.answerKey,
    required this.answerControllers,
    required this.onEditBoundingBox,
    required this.onAnswerChanged,
    required this.onForceCorrectChanged,
  });

  @override
  State<AnswerSheetTable> createState() => _AnswerSheetTableState();
}

class _AnswerSheetTableState extends State<AnswerSheetTable> {
  final ScrollController verticalBodyController = ScrollController();
  final ScrollController horizontalBodyController = ScrollController();
  final ScrollController verticalNumberController = ScrollController();
  final ScrollController horizontalHeaderController = ScrollController();

  bool _isSyncingScroll = false;

  // Initializes synchronized scrolling between body and header/number columns.
  @override
  void initState() {
    super.initState();

    verticalBodyController.addListener(() {
      if (_isSyncingScroll) return;
      _isSyncingScroll = true;
      verticalNumberController.jumpTo(verticalBodyController.offset);
      _isSyncingScroll = false;
    });

    verticalNumberController.addListener(() {
      if (_isSyncingScroll) return;
      _isSyncingScroll = true;
      verticalBodyController.jumpTo(verticalNumberController.offset);
      _isSyncingScroll = false;
    });

    horizontalBodyController.addListener(() {
      if (_isSyncingScroll) return;
      _isSyncingScroll = true;
      horizontalHeaderController.jumpTo(horizontalBodyController.offset);
      _isSyncingScroll = false;
    });

    horizontalHeaderController.addListener(() {
      if (_isSyncingScroll) return;
      _isSyncingScroll = true;
      horizontalBodyController.jumpTo(horizontalHeaderController.offset);
      _isSyncingScroll = false;
    });
  }

  // Disposes all scroll controllers to avoid memory leaks.
  @override
  void dispose() {
    verticalBodyController.dispose();
    horizontalBodyController.dispose();
    verticalNumberController.dispose();
    horizontalHeaderController.dispose();
    super.dispose();
  }

  // Builds the complete answer sheet table layout with fixed headers and columns.
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: Stack(
        children: [
          // Table Body
          Positioned(
            left: 50,
            top: 40,
            right: 0,
            bottom: 0,
            child: Scrollbar(
              controller: horizontalBodyController,
              thumbVisibility: true,
              thickness: 6,
              radius: Radius.circular(10),
              interactive: true,
              child: SingleChildScrollView(
                controller: horizontalBodyController,
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  controller: verticalBodyController,
                  scrollDirection: Axis.vertical,
                  child: Column(
                    children: List.generate(widget.answerKey.length, (index) {
                      final Answer studentAnswer =
                          widget.answerSheet.answers[index];
                      final isCorrect = (studentAnswer.correct == true) ||
                          (studentAnswer.forceCorrect == true);
                      final bgColor = isCorrect
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.red.withValues(alpha: 0.2);
                      return IntrinsicHeight(
                        child: Row(
                          children: [
                            _buildTableCell(
                                context,
                                widget.answerKey[index].ans.join(', '),
                                null,
                                120,
                                bgColor,
                                index,
                                null),
                            _buildEditableCell(
                                context,
                                widget.answerControllers[index],
                                180,
                                bgColor,
                                index),
                            _buildTableCell(
                              context,
                              null,
                              studentAnswer.bbx == null
                                  ? Icons.add_box
                                  : Icons.edit,
                              125,
                              bgColor,
                              index,
                              () {
                                widget.onEditBoundingBox(index);
                              },
                            ),
                            _buildForceCorrectToggle(
                                context,
                                studentAnswer.forceCorrect ?? false,
                                100,
                                bgColor,
                                index, (bool newValue) {
                              widget.onForceCorrectChanged(index, newValue);
                            }),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),

          // Fixed Column (No.)
          Positioned(
            left: 0,
            top: 40,
            bottom: 0,
            width: 50,
            child: Scrollbar(
              scrollbarOrientation: ScrollbarOrientation.left,
              controller: verticalBodyController,
              thumbVisibility: true,
              thickness: 6,
              radius: Radius.circular(10),
              interactive: true,
              child: SingleChildScrollView(
                controller: verticalNumberController,
                child: Column(
                  children: List.generate(widget.answerKey.length, (index) {
                    final Answer studentAnswer =
                        widget.answerSheet.answers[index];
                    final isCorrect = (studentAnswer.correct == true) ||
                        (studentAnswer.forceCorrect == true);
                    final bgColor = isCorrect
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2);
                    return _buildTableCell(context, "${index + 1}", null, 50,
                        bgColor, index, null);
                  }),
                ),
              ),
            ),
          ),

          // Fixed Header Row
          Positioned(
            left: 50,
            top: 0,
            right: 0,
            height: 40,
            child: SingleChildScrollView(
              controller: horizontalHeaderController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildHeaderCell(context, correctAnswer, 120),
                  _buildHeaderCell(context, studentAnswer, 180),
                  _buildHeaderCell(context, answerPosition, 125),
                  _buildHeaderCell(context, forceCorrect, 100),
                ],
              ),
            ),
          ),

          // Top-left corner (fixed No. header)
          Positioned(
            left: 0,
            top: 0,
            width: 50,
            height: 40,
            child: _buildHeaderCell(context, number, 50),
          ),
        ],
      ),
    );
  }

  // Builds a header cell with bold text and styled background.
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

  // Builds a table cell that displays text or an icon (used for view/edit bounding box).
  Widget _buildTableCell(
    BuildContext context,
    String? text,
    IconData? icon,
    double width,
    Color bgColor,
    int index,
    VoidCallback? onTap,
  ) {
    return Container(
      width: width,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(
          color: Theme.of(context).colorScheme.inverseSurface,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
          child: icon == null
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    text ?? '',
                    style: TextStyle(
                      fontSize:
                          Theme.of(context).textTheme.bodyMedium?.fontSize,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (text != null)
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            text,
                            style: TextStyle(
                              fontSize: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.fontSize,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Icon(
                      icon,
                      size: 16,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // Builds a table cell with a TextFormField for editing the student's answer.
  Widget _buildEditableCell(
      BuildContext context,
      TextEditingController controller,
      double width,
      Color bgColor,
      int index) {
    return Container(
      width: width,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(
          color: Theme.of(context).colorScheme.inverseSurface,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: TextFormField(
          controller: controller,
          textAlignVertical: TextAlignVertical.center,
          style: TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
          ),
          onChanged: (newAnswer) {
            widget.onAnswerChanged(index, newAnswer);
          },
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

  // Builds a toggle switch cell to manually mark an answer as correct.
  Widget _buildForceCorrectToggle(BuildContext context, bool value,
      double width, Color bgColor, int index, ValueChanged<bool> onChanged) {
    return Container(
      width: width,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(
          color: Theme.of(context).colorScheme.inverseSurface,
          width: 1,
        ),
      ),
      child: SizedBox(
        width: 30,
        height: 35,
        child: Transform.scale(
          scale: 0.6,
          child: Switch(
            value: value,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
