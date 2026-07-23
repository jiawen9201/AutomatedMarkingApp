// File: save_temp_and_open_file.dart
// Saves a file temporarily and opens it using the default system app.
// Useful for previewing generated files like PDFs or Excel before user saves them permanently.

import 'dart:io';
import 'dart:typed_data';
import 'package:automark/src/exceptions/exceptions.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

/// Saves the given [bytes] as a temporary file with the specified [fileName] and [extension],
/// then opens the file using the system's default application.
/// 
/// - Throws [TExceptions] or original exception if saving or opening fails.
Future<void> saveTempAndOpenFile(
    Uint8List bytes, String fileName, String extension) async {
  try {
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/$fileName.$extension';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);
    await OpenFile.open(file.path);
  } catch (e) {
    final ex = e is Exception ? e : const TExceptions();
    throw ex;
  }
}
