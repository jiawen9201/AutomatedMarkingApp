// File: view_analysis_screen.dart
// Widget that displays graphical analysis of quiz results.
// Shows per-question accuracy and score distribution graphs with tooltips.
// Allows export of summary or detailed reports in PDF/Excel formats.
// Used to review quiz performance across multiple answer sheets in the UI.

import 'dart:typed_data';
import 'package:automark/src/common_widgets/dialog/custom_dialog.dart';
import 'package:automark/src/common_widgets/overlay/overlay_widget.dart';
import 'package:automark/src/constants/colors.dart';
import 'package:automark/src/constants/sizes.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/controllers/quiz_controller.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:automark/src/services/report/generate_xlsx_report.dart';
import 'package:automark/src/services/report/pdf_quiz_detailed_report.dart';
import 'package:automark/src/services/report/pdf_quiz_summary_report.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

class ViewAnalysisScreen extends StatefulWidget {
  final QuizModel quiz;
  final List<AnswerSheetModel> answerSheets;
  const ViewAnalysisScreen(
      {super.key, required this.quiz, required this.answerSheets});

  @override
  State<ViewAnalysisScreen> createState() => _ViewAnalysisScreenState();
}

class _ViewAnalysisScreenState extends State<ViewAnalysisScreen> {
  final controller = Get.find<QuizController>();
  int currentPage = 0;
  final int barsPerPage = 10;

  late List<double> perQuestionAccuracy;
  late List<int> scoreDistribution;
  late int maxMarks;
  late int minMarks;
  late double avgMarks;
  late int scoreInterval;

  late List<int> correctCounts;
  late List<int> totalCounts;

  // Initializes analysis state by calculating accuracy and distribution from answer sheets.
  @override
  void initState() {
    super.initState();
    _calculateAnalysis();
  }

  // Processes answer sheets to compute per-question accuracy and score distribution.
  void _calculateAnalysis() {
    final answerSheets = widget.answerSheets;
    if (answerSheets.isEmpty) {
      perQuestionAccuracy = [];
      scoreDistribution = [];
      maxMarks = 0;
      minMarks = 0;
      avgMarks = 0;
      correctCounts = [];
      totalCounts = [];
      return;
    }

    final int totalQuestions = answerSheets.first.answers.length;
    final List<int> correctCountsLocal = List.filled(totalQuestions, 0);
    final List<int> totalCountsLocal = List.filled(totalQuestions, 0);
    final List<int> allScores = [];

    for (final sheet in answerSheets) {
      allScores.add(sheet.marks);
      for (final ans in sheet.answers) {
        final isForceCorrect = ans.forceCorrect == true;
        final isCorrect = (ans.correct == true) || isForceCorrect;
        if (ans.ansID > 0 && ans.ansID <= totalQuestions) {
          totalCountsLocal[ans.ansID - 1]++;
          if (isCorrect) correctCountsLocal[ans.ansID - 1]++;
        }
      }
    }

    correctCounts = correctCountsLocal;
    totalCounts = totalCountsLocal;

    perQuestionAccuracy = List.generate(totalQuestions, (i) {
      if (totalCounts[i] == 0) return 0.0;
      return (correctCounts[i] / totalCounts[i]) * 100.0;
    });

    allScores.sort();
    maxMarks = allScores.last;
    minMarks = allScores.first;
    avgMarks = allScores.reduce((a, b) => a + b) / allScores.length;

    // Calculate max possible score (assuming 1 mark per question)
    final maxPossibleScore =
        totalQuestions; // adapt if marks per question is >1

    // Choose bin size based on maxPossibleScore
    if (maxPossibleScore <= 10) {
      scoreInterval = 2;
    } else if (maxPossibleScore <= 50) {
      scoreInterval = 5;
    } else {
      scoreInterval = 10;
    }

    final int maxScoreBin = ((maxMarks / scoreInterval).ceil()) * scoreInterval;
    final int bins = (maxScoreBin / scoreInterval).ceil();
    scoreDistribution = List.filled(bins, 0);

    for (final score in allScores) {
      int index;
      if (score == 0) {
        index = 0;
      } else {
        index = ((score - 1) / scoreInterval).floor();
      }
      if (index < scoreDistribution.length) {
        scoreDistribution[index]++;
      }
    }
  }

  // Builds the full analysis screen with quiz statistics, graphs, and export options.
  @override
  Widget build(BuildContext context) {
    int totalPages = (perQuestionAccuracy.length / barsPerPage).ceil();
    int start = currentPage * barsPerPage;
    int end = (start + barsPerPage).clamp(0, perQuestionAccuracy.length);
    final currentBars = perQuestionAccuracy.sublist(start, end);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(CupertinoIcons.back),
        ),
        title: const Text(quizAnalysis),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              onPressed: () => _showExportResultsDialog(context),
              icon: const Icon(Icons.print),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(defaultSize),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Wrap(
                spacing: 20,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _buildStatItem(Icons.folder, quizTitle, widget.quiz.quizName),
                  _buildStatItem(Icons.file_copy, totalSheets,
                      '${widget.answerSheets.length}'),
                  _buildStatItem(Icons.calculate, averageMarks,
                      avgMarks.toStringAsFixed(2)),
                  _buildStatItem(
                      CupertinoIcons.sort_up, highestMarks, '$maxMarks'),
                  _buildStatItem(
                      CupertinoIcons.sort_down, lowestMarks, '$minMarks'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 15),
            // Per-question Accuracy title
            Text(
              perQuestionAccuracyGraphLabel,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            // Per-question accuracy chart with fixed height:
            SizedBox(
              height: MediaQuery.of(context).size.height / 2,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: [
                    for (int i = 0; i < currentBars.length; i++)
                      BarChartGroupData(
                        x: i + 1 + start,
                        barRods: [
                          BarChartRodData(
                              toY: currentBars[i],
                              width: 12,
                              color: Theme.of(context).colorScheme.secondary),
                        ],
                      ),
                  ],
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Padding(
                        padding: EdgeInsets.only(top: 2.0),
                        child: Text(question,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      axisNameSize: 20,
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) =>
                            Text('${value.toInt()}'),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Padding(
                        padding: EdgeInsets.only(bottom: 8.0),
                        child: Text(percentageOfCorrect,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      axisNameSize: 24,
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) =>
                            Text('${value.toInt()}'),
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) => Theme.of(context)
                          .colorScheme
                          .secondary
                          .withValues(alpha: 0.8),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final questionNum = group.x;
                        final percentage = rod.toY;
                        final correct = correctCounts[questionNum - 1];
                        final total = totalCounts[questionNum - 1];

                        return BarTooltipItem(
                          'Q$questionNum\n${percentage.toStringAsFixed(2)}%\n$correct/$total ✓',
                          TextStyle(
                              color: Theme.of(context).colorScheme.onSecondary),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: currentPage > 0
                      ? () => setState(() => currentPage--)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Page ${currentPage + 1} of $totalPages'),
                IconButton(
                  onPressed: currentPage < totalPages - 1
                      ? () => setState(() => currentPage++)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 5),
            const Divider(),
            const SizedBox(height: 15),
            // Score Distribution title
            Text(
              marksDistributionGraphLabel,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            // Score Distribution chart with fixed height:
            SizedBox(
              height: MediaQuery.of(context).size.height / 2,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: [
                    for (int i = 0; i < scoreDistribution.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                              toY: scoreDistribution[i].toDouble(),
                              width: 12,
                              color: Theme.of(context).colorScheme.secondary),
                        ],
                      ),
                  ],
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Padding(
                        padding: EdgeInsets.only(top: 2.0),
                        child: Text(marksRange,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      axisNameSize: 20,
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final int index = value.toInt();
                          if (index < 0 || index >= scoreDistribution.length) {
                            return const Text('');
                          }

                          final int startRange =
                              index * scoreInterval + (index == 0 ? 0 : 1);
                          final int endRange = (index + 1) * scoreInterval;
                          return Text('$startRange-$endRange');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Padding(
                        padding: EdgeInsets.only(bottom: 6.0),
                        child: Text(numberOfStudents,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      axisNameSize: 24,
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) =>
                            Text(value.toInt().toString()),
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (group) => Theme.of(context)
                          .colorScheme
                          .secondary
                          .withValues(alpha: 0.8),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final int startRange =
                            group.x * scoreInterval + (group.x == 0 ? 0 : 1);
                        final int endRange = (group.x + 1) * scoreInterval;
                        final int studentCount = rod.toY.toInt();

                        return BarTooltipItem(
                          'Marks $startRange-$endRange\n$studentCount',
                          TextStyle(
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Builds a small statistics item with icon, label, and value.
  Widget _buildStatItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: Theme.of(context).textTheme.bodyMedium?.fontSize),
        const SizedBox(width: 6),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium,
            children: [
              TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              TextSpan(text: value),
            ],
          ),
        ),
      ],
    );
  }

  // Displays a dialog allowing user to choose report type and format, and trigger export or preview.
  void _showExportResultsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        String selectedType = 'summary';
        String selectedFormat = 'pdf';

        Future<Uint8List> generateReportBytes() {
          if (selectedType == 'summary') {
            return selectedFormat == 'pdf'
                ? PdfQuizSummaryReport.generate(
                    avgMarks: avgMarks,
                    highMarks: maxMarks,
                    lowMarks: minMarks,
                    quiz: widget.quiz,
                    answerSheets: widget.answerSheets,
                  )
                : generateSummaryExcelReport(
                    avgMarks: avgMarks,
                    highMarks: maxMarks,
                    lowMarks: minMarks,
                    quiz: widget.quiz,
                    answerSheets: widget.answerSheets,
                  );
          } else {
            return selectedFormat == 'pdf'
                ? PdfQuizDetailedReport.generate(
                    avgMarks: avgMarks,
                    highMarks: maxMarks,
                    lowMarks: minMarks,
                    quiz: widget.quiz,
                    answerSheets: widget.answerSheets,
                  )
                : generateDetailedExcelReport(
                    avgMarks: avgMarks,
                    highMarks: maxMarks,
                    lowMarks: minMarks,
                    quiz: widget.quiz,
                    answerSheets: widget.answerSheets,
                  );
          }
        }

        String buildFileName() {
          final type = selectedType;
          final name = widget.quiz.quizName.toLowerCase();
          return '${type}_report_$name.$selectedFormat';
        }

        Future<void> handlePreview() async {
          OverlayHelper.showOverlay(context, message: generatingPreview);
          final bytes = await generateReportBytes();
          bool success = await controller.generateReportReview(
              bytes, buildFileName(), selectedFormat);
          if (success) {
            Navigator.pop(Get.context!);
          }
          OverlayHelper.removeOverlay();
        }

        Future<void> handleExport() async {
          OverlayHelper.showOverlay(context, message: generatingReport);
          final bytes = await generateReportBytes();
          bool success =
              await controller.downloadReport(bytes, buildFileName());
          if (success) {
            Navigator.pop(Get.context!);
          }
          OverlayHelper.removeOverlay();
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return CustomDialog(
              title: exportReport,
              contentWidget: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 5),
                    const Text(chooseReportType,
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(summaryLabel),
                      value: 'summary',
                      groupValue: selectedType,
                      onChanged: (value) =>
                          setState(() => selectedType = value!),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                    ),
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(detailedLabel),
                      value: 'detailed',
                      groupValue: selectedType,
                      onChanged: (value) =>
                          setState(() => selectedType = value!),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(height: 10),
                    const Text(chooseFileFormat,
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(pdfLabel),
                      value: 'pdf',
                      groupValue: selectedFormat,
                      onChanged: (value) => setState(() {
                        selectedFormat = value!;
                      }),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                    ),
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(excelLabel),
                      value: 'xlsx',
                      groupValue: selectedFormat,
                      onChanged: (value) =>
                          setState(() => selectedFormat = value!),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: handlePreview,
                  child: const Text(preview),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: handleExport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainGreenColor,
                    side: const BorderSide(color: AppColors.mainGreenColor),
                  ),
                  child: const Text(export),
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
            );
          },
        );
      },
    );
  }
}
