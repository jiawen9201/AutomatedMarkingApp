// File: pdf_quiz_summary_report.dart
// This file generates a summary PDF report of quiz results.
// It includes overall stats (average, highest, lowest marks) and a summary table of student performances.

import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';

class PdfQuizSummaryReport {
  /// Generates a quiz summary report as a PDF with statistics and a student table.
  static Future<Uint8List> generate({
    required double avgMarks,
    required int highMarks,
    required int lowMarks,
    required QuizModel quiz,
    required List<AnswerSheetModel> answerSheets,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      header: (context) => _buildHeader(quiz),
      footer: (context) => _buildFooter(context),
      build: (context) => [
        _buildTitle(quizSummaryReportTitle),
        pw.SizedBox(height: 15),
        _buildSummaryStats(
          avgMarks: avgMarks,
          highMarks: highMarks,
          lowMarks: lowMarks,
          totalNumSheets: answerSheets.length,
        ),
        pw.SizedBox(height: 15),
        _buildSummaryTable(answerSheets),
      ],
    ));

    return pdf.save();
  }

  /// Builds the header showing quiz title and generation timestamp.
  static pw.Widget _buildHeader(QuizModel quiz, {double pageWidth = 500}) {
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

  /// Builds the footer showing current page number.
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

  /// Builds the title for the report page.
  static pw.Widget _buildTitle(String title) {
    return pw.Center(
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  /// Builds a summary section showing total sheets, average, high and low marks.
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

  /// Builds a table listing each student's name, questions answered correctly, and marks.
  static pw.Widget _buildSummaryTable(List<AnswerSheetModel> answerSheets) {
    final headers = [number, name, questionsAnsweredCorrectly, marks];
    final data = List.generate(answerSheets.length, (i) {
      final correctIDs = answerSheets[i]
          .answers
          .where((a) => a.correct || (a.forceCorrect ?? false))
          .map((a) => a.ansID)
          .toList();

      return [
        '${i + 1}',
        answerSheets[i].studentName,
        correctIDs.join(', '),
        answerSheets[i].marks.toString(),
      ];
    });

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      cellHeight: 20,
      columnWidths: {
        0: pw.FixedColumnWidth(1.5 * PdfPageFormat.cm),
        1: pw.FixedColumnWidth(5 * PdfPageFormat.cm),
        2: pw.FixedColumnWidth(8 * PdfPageFormat.cm),
        3: pw.FixedColumnWidth(2 * PdfPageFormat.cm),
      },
      headerAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.center,
      },
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.center,
      },
    );
  }
}
