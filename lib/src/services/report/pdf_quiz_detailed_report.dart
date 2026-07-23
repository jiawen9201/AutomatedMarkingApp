// File: pdf_quiz_detailed_report.dart
// This file generates a detailed PDF report for a quiz using the pdf package.
// It includes student answers, marking indicators, and summary statistics (average, high, low scores).
// The report supports pagination and organizes answers into tables based on a configurable number of questions per page.

import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';

class PdfQuizDetailedReport {
  /// Generates a detailed quiz report as a landscape PDF.
  /// Includes summary stats and answer table per student.
  static Future<Uint8List> generate({
    required double avgMarks,
    required int highMarks,
    required int lowMarks,
    required QuizModel quiz,
    required List<AnswerSheetModel> answerSheets,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      header: (context) => _buildHeader(quiz),
      footer: (context) => _buildFooter(context),
      build: (context) => [
        _buildTitle(quizDetailedReportTitle),
        pw.SizedBox(height: 15),
        _buildSummaryStats(
          avgMarks: avgMarks,
          highMarks: highMarks,
          lowMarks: lowMarks,
          totalNumSheets: answerSheets.length,
        ),
        pw.SizedBox(height: 15),
        ..._buildChunkedDetailedTables(quiz, answerSheets,
            maxQuestionsPerPage: 10),
      ],
    ));

    return pdf.save();
  }

  /// Builds the PDF header showing quiz title and generation time.
  static pw.Widget _buildHeader(QuizModel quiz, {double pageWidth = 750}) {
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm ').format(now);

    final dateWidth = 160.0;
    final titleWidth = pageWidth - dateWidth - 30;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: titleWidth,
              child: pw.Text(
                '$quizTitle: ${quiz.quizName}',
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                maxLines: 3, // limit max lines if you want
                overflow: pw.TextOverflow.clip,
              ),
            ),
            pw.SizedBox(width: 10),
            pw.Container(
              width: dateWidth,
              child: pw.Text(
                '$generatedAt: $formattedDate',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                textAlign: pw.TextAlign.right,
              ),
            ),
          ],
        ),
        pw.Divider(),
        pw.SizedBox(height: 5),
      ],
    );
  }

  /// Builds the footer displaying current page number.
  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
      ),
    );
  }

  /// Builds the title widget for the report page.
  static pw.Widget _buildTitle(String title) {
    return pw.Center(
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  /// Displays quiz summary: total sheets, average, high, and low scores.
  static pw.Widget _buildSummaryStats({
    required double avgMarks,
    required int highMarks,
    required int lowMarks,
    required int totalNumSheets,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('$totalSheets: $totalNumSheets'),
        pw.SizedBox(height: 4),
        pw.Text('$averageMarks: ${avgMarks.toStringAsFixed(2)}'),
        pw.SizedBox(height: 4),
        pw.Text('$highestMarks: $highMarks'),
        pw.SizedBox(height: 4),
        pw.Text('$lowestMarks: $lowMarks'),
      ],
    );
  }

  /// Splits the full question list into chunks and builds a detailed answer table for each chunk.
  /// Each page includes questions, student answers with correct/wrong marks, and total score.
  static List<pw.Widget> _buildChunkedDetailedTables(
    QuizModel quiz,
    List<AnswerSheetModel> answerSheets, {
    int maxQuestionsPerPage = 5,
  }) {
    final questionIDs = quiz.answerKey.map((q) => q.ansID).toList();
    final totalQuestions = questionIDs.length;

    final List<pw.Widget> pages = [];

    for (int start = 0; start < totalQuestions; start += maxQuestionsPerPage) {
      final end = (start + maxQuestionsPerPage).clamp(0, totalQuestions);
      final chunkQuestions = questionIDs.sublist(start, end);
      final isLastChunk = end == totalQuestions;

      final headers = [
        number,
        name,
        ...chunkQuestions.map((q) {
          final idx = questionIDs.indexOf(q) + 1;
          return 'Q$idx';
        }),
        if (isLastChunk) marks,
      ];

      final answerKeyRow = [
        '',
        answerKey,
        ...chunkQuestions.map((q) {
          final keyEntry = quiz.answerKey.firstWhere((a) => a.ansID == q);
          return keyEntry.ans.join(', ');
        }),
        if (isLastChunk) '',
      ];

      final data = List.generate(answerSheets.length, (i) {
        final sheet = answerSheets[i];
        return [
          '${i + 1}',
          sheet.studentName,
          ...chunkQuestions.map((id) {
            final answer = sheet.answers.firstWhere(
              (a) => a.ansID == id,
              orElse: () => Answer(ansID: id, ans: '', correct: false),
            );

            final isCorrect = answer.correct || (answer.forceCorrect ?? false);
            final symbol = isCorrect ? '(/)' : '(X)';
            final ansText = answer.ans.isEmpty ? '-' : answer.ans;

            return '$ansText $symbol';
          }),
          if (isLastChunk) sheet.marks.toString(),
        ];
      });

      final allRows = [answerKeyRow, ...data];

      // Add the widgets flat, NOT wrapped in Column:
      pages.add(pw.Text(
        'Questions ${start + 1} to $end',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
      ));
      pages.add(pw.SizedBox(height: 10));

      pages.add(pw.TableHelper.fromTextArray(
        headers: headers,
        data: allRows,
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
        cellHeight: 20,
        cellAlignments: {
          0: pw.Alignment.center,
          1: pw.Alignment.centerLeft,
          for (int i = 2; i < headers.length; i++) i: pw.Alignment.center,
        },
        headerAlignments: {
          0: pw.Alignment.center,
          1: pw.Alignment.centerLeft,
          for (int i = 2; i < headers.length; i++) i: pw.Alignment.center,
        },
        columnWidths: {
          0: pw.FixedColumnWidth(1.5 * PdfPageFormat.cm),
          1: pw.FixedColumnWidth(4 * PdfPageFormat.cm),
          for (int i = 2; i < headers.length - (isLastChunk ? 1 : 0); i++)
            i: pw.FixedColumnWidth(2 * PdfPageFormat.cm),
          if (isLastChunk)
            headers.length - 1: pw.FixedColumnWidth(2 * PdfPageFormat.cm),
        },
      ));

      pages.add(pw.SizedBox(height: 20));
    }

    return pages;
  }
}
