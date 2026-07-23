// File: generate_xlsx_report.dart
// This file provides utility functions to generate Excel reports (summary and detailed)
// for quiz results using the excel package. It includes formatting styles, header writing,
// and logic to populate student answer data with marking indicators.

import 'dart:typed_data';
import 'package:automark/src/constants/text_strings.dart';
import 'package:automark/src/features/core/models/answer_sheet_model.dart';
import 'package:automark/src/features/core/models/quiz_model.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

final titleStyle = CellStyle(bold: true, fontSize: 16);
final labelStyle = CellStyle(bold: true);
final headerStyle = CellStyle(bold: true);
final correctStyle =
    CellStyle(fontColorHex: ExcelColor.fromHexString('#008000'));
final wrongStyle =
    CellStyle(fontColorHex: ExcelColor.fromHexString('#FF0000'));

/// Writes the quiz metadata (title, generated time, stats) to the top of the Excel sheet.
void _writeReportHeader(
  Sheet sheet,
  String title,
  QuizModel quiz,
  int totalNumberOfSheets,
  double avgMarks,
  int highMarks,
  int lowMarks,
) {
  final titleRowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
    CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: titleRowIndex),
    TextCellValue(title),
    cellStyle: titleStyle,
  );
  sheet.appendRow([TextCellValue('')]);

  final now = DateTime.now();
  final formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(now);

  int rowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue(generatedAt),
      cellStyle: labelStyle);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      TextCellValue(formattedDate));

  rowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue(quizTitle),
      cellStyle: labelStyle);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      TextCellValue(quiz.quizName));

  rowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue(totalSheets),
      cellStyle: labelStyle);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      IntCellValue(totalNumberOfSheets));

  rowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue(averageMarks),
      cellStyle: labelStyle);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      DoubleCellValue(avgMarks));

  rowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue(highestMarks),
      cellStyle: labelStyle);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      IntCellValue(highMarks));

  rowIndex = sheet.maxRows;
  sheet.appendRow([]);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
      TextCellValue(lowestMarks),
      cellStyle: labelStyle);
  sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
      IntCellValue(lowMarks));

  sheet.appendRow([TextCellValue('')]);
}

/// Applies bold header styling to a specific row of cells in the sheet.
void _applyHeaderStyle(Sheet sheet, int rowIndex, int columnCount) {
  for (int col = 0; col < columnCount; col++) {
    final cellIndex = CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex);
    final cell = sheet.cell(cellIndex);
    cell.cellStyle = headerStyle;
  }
}

/// Generates an Excel report showing each student’s name, correct answers, and total marks.
Future<Uint8List> generateSummaryExcelReport({
  required double avgMarks,
  required int highMarks,
  required int lowMarks,
  required QuizModel quiz,
  required List<AnswerSheetModel> answerSheets,
}) async {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];

  _writeReportHeader(
    sheet,
    quizSummaryReportTitle,
    quiz,
    answerSheets.length,
    avgMarks,
    highMarks,
    lowMarks,
  );

  // Header
  final headers = [
    TextCellValue(number),
    TextCellValue(name),
    TextCellValue(questionsAnsweredCorrectly),
    TextCellValue(marks)
  ];
  sheet.appendRow(headers);
  _applyHeaderStyle(sheet, sheet.maxRows - 1, headers.length);

  // Body
  for (var i = 0; i < answerSheets.length; i++) {
    final correctIDs = answerSheets[i]
        .answers
        .where((a) => a.correct || (a.forceCorrect ?? false))
        .map((a) => a.ansID)
        .toList();

    final correctDisplay = correctIDs.join(', ');
    sheet.appendRow([
      IntCellValue(i + 1),
      TextCellValue(answerSheets[i].studentName),
      TextCellValue(correctDisplay),
      IntCellValue(answerSheets[i].marks),
    ]);
  }

  final bytes = excel.encode();
  if (bytes == null) throw Exception('Excel encoding failed');
  return Uint8List.fromList(bytes);
}

/// Generates an Excel report with per-question results for each student, including the answer key, markings, and total marks.
Future<Uint8List> generateDetailedExcelReport({
  required double avgMarks,
  required int highMarks,
  required int lowMarks,
  required QuizModel quiz,
  required List<AnswerSheetModel> answerSheets,
}) async {
  final excel = Excel.createExcel();
  final sheet = excel['Sheet1'];

  _writeReportHeader(
    sheet,
    quizDetailedReportTitle,
    quiz,
    answerSheets.length,
    avgMarks,
    highMarks,
    lowMarks,
  );

  final questionIDs = quiz.answerKey.map((q) => q.ansID).toList();

  // Header row
  final headers = [
    TextCellValue(number),
    TextCellValue(name),
    ...questionIDs.map((id) => TextCellValue('Q$id')),
    TextCellValue(marks)
  ];
  sheet.appendRow(headers);
  _applyHeaderStyle(sheet, sheet.maxRows - 1, headers.length);

  // Answer key row
  final answerKeyRow = [
    TextCellValue(''),
    TextCellValue(answerKey),
    ...quiz.answerKey.map((a) => TextCellValue(a.ans.join(', '))),
    TextCellValue('')
  ];
  sheet.appendRow(answerKeyRow);
  _applyHeaderStyle(sheet, sheet.maxRows - 1, answerKeyRow.length);

  // Student rows
  for (var i = 0; i < answerSheets.length; i++) {
    final rowIndex = sheet.maxRows;
    sheet.appendRow([]); // reserve empty row

    sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
        IntCellValue(i + 1));
    sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
        TextCellValue(answerSheets[i].studentName));

    for (int j = 0; j < questionIDs.length; j++) {
      final id = questionIDs[j];
      final answer = answerSheets[i].answers.firstWhere(
            (a) => a.ansID == id,
            orElse: () => Answer(ansID: id, ans: '', correct: false),
          );

      final ans = answer.ans.isEmpty ? '-' : answer.ans;
      final isCorrect = answer.correct || (answer.forceCorrect ?? false);
      final symbol = isCorrect ? '(/)' : '(X)';
      final text = '$ans $symbol';

      sheet.updateCell(
        CellIndex.indexByColumnRow(columnIndex: 2 + j, rowIndex: rowIndex),
        TextCellValue(text),
        cellStyle: isCorrect ? correctStyle : wrongStyle,
      );
    }

    sheet.updateCell(
        CellIndex.indexByColumnRow(
            columnIndex: 2 + questionIDs.length, rowIndex: rowIndex),
        IntCellValue(answerSheets[i].marks));
  }

  final bytes = excel.encode();
  if (bytes == null) throw Exception('Excel encoding failed');
  return Uint8List.fromList(bytes);
}
