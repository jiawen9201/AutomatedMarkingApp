// File: annotated_answer_sheet.dart
// Widget for displaying a student's annotated answer sheet with bounding boxes and correctness indicators.
// Includes logic to scale and overlay answer regions based on bounding box coordinates and image size.

import 'dart:async';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';

class AnnotatedAnswerSheet extends StatelessWidget {
  final String imageUrl;
  final List<Answer> answers;
  final List<AnswerKey> answerKey;
  final bool showAnswer;

  const AnnotatedAnswerSheet({
    super.key,
    required this.imageUrl,
    required this.answers,
    required this.answerKey,
    required this.showAnswer,
  });

  @override
  Widget build(BuildContext context) {
    // Find the minimum height among all bounding boxes (used for font sizing)
    final minBoxHeight = answers
        .where((a) => a.bbx != null)
        .map((a) => (a.bbx!.bottom - a.bbx!.top))
        .fold<double>(double.infinity, (prev, h) => h < prev ? h : prev);

    return LayoutBuilder(
      builder: (context, constraints) {
        return FutureBuilder<Size>(
          future: getImageSize(imageUrl), // Load the actual image size
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final imageSize = snapshot.data!;

            final maxHeight =
                MediaQuery.of(context).size.height * 0.5; // 50% of screen
            final maxWidth = MediaQuery.of(context).size.width -
                2 * defaultSize; // leave a margin
                
            double imageHeight = imageSize.height;
            double imageWidth = imageSize.width;

            // Determine scaling factor based on available screen space
            final heightRatio = maxHeight / imageHeight;
            final widthRatio = maxWidth / imageWidth;
            final scale = heightRatio < widthRatio ? heightRatio : widthRatio;

            if (scale < 1.0) {
              imageHeight *= scale;
              imageWidth *= scale;
            }

            final minFontSize = minBoxHeight * imageHeight;
            final fontSize = minFontSize.clamp(6.0, 16.0);

            return Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.inverseSurface,
                      width: 1.0,
                    ),
                  ),
                  child: InteractiveViewer(
                    maxScale: 5.0,
                    minScale: 1.0,
                    boundaryMargin: const EdgeInsets.all(75),
                    child: SizedBox(
                      width: imageWidth,
                      height: imageHeight,
                      child: Stack(
                        children: [
                          Image.network(
                            imageUrl,
                            width: imageWidth,
                            height: imageHeight,
                            fit: BoxFit.fill,
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                              child: Text("Failed to load image"),
                            ),
                          ),
                          ...answers.where((a) => a.bbx != null).map((answer) {
                            final box = answer.bbx!;
                            final top = box.top * imageHeight;
                            final bottom = box.bottom * imageHeight;
                            final left = box.left * imageWidth;
                            final right = box.right * imageWidth;
                            final width = right - left;
                            final height = bottom - top;

                            final matchingKey = answerKey.firstWhere(
                              (k) => k.ansID == answer.ansID,
                              orElse: () =>
                                  AnswerKey(ansID: answer.ansID, ans: []),
                            );
                            final correctAnswerStr = matchingKey.ans.join("/");

                            final isForceCorrect = answer.forceCorrect == true;
                            final isCorrect =
                                (answer.correct == true) || isForceCorrect;

                            String labelText = "${answer.ansID}: ${answer.ans}";
                            if (isForceCorrect) {
                              labelText += " (✓)";
                            } else if (!isCorrect) {
                              labelText += " ✗ ($correctAnswerStr)";
                            }

                            return Positioned(
                              left: left,
                              top: top,
                              width: width,
                              height: height,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: isCorrect
                                            ? Colors.green
                                            : Colors.red,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  if (showAnswer)
                                    Positioned(
                                      left: 0,
                                      bottom: height,
                                      child: Container(
                                        constraints:
                                            BoxConstraints(maxWidth: width * 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        color:
                                            Colors.black.withValues(alpha: 0.5),
                                        child: Text(
                                          labelText,
                                          style: TextStyle(
                                              fontSize: fontSize * 0.9,
                                              color: isCorrect
                                                  ? Colors.green
                                                  : Colors.red,
                                              fontWeight: FontWeight.bold,
                                              overflow: TextOverflow.ellipsis),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                // Instruction text below the annotated image
                Row(
                  children: [
                    Icon(Icons.info,
                        size: Theme.of(context).textTheme.bodyLarge!.fontSize,
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                    const SizedBox(width: 7.5),
                    Expanded(
                      child: Text(
                        instructionForMarkedAnswerSheet,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Get the actual pixel dimensions of a network image
Future<Size> getImageSize(String url) async {
  final completer = Completer<Size>();
  final image = NetworkImage(url);

  image.resolve(const ImageConfiguration()).addListener(
    ImageStreamListener((ImageInfo info, bool _) {
      final myImage = info.image;
      completer.complete(Size(
        myImage.width.toDouble(),
        myImage.height.toDouble(),
      ));
    }),
  );

  return completer.future;
}
