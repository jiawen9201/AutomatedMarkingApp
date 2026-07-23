// File: download_service.dart
// This file defines a service class responsible for downloading files
// and exporting byte data to the Android Downloads directory. It ensures
// file uniqueness and notifies the media scanner to update file visibility.

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class DownloadService {
  final Dio _dio = Dio(); // Dio instance for handling HTTP downloads
  final Directory downloadDir = Directory(
      "/storage/emulated/0/Download"); // Default download directory on Android

  /// Downloads a file from a URL and saves it in the device's Downloads folder.
  /// Returns the local file path if successful, or an error message on failure.
  Future<String> downloadFile(String fileUrl, String fileName) async {
    try {
      // Generate a unique file path to prevent overwriting existing files
      String filePath = await _getUniqueFilePath(fileName);

      // Perform the file download
      await _dio.download(fileUrl, filePath);

      // Refresh the media store to make the file visible in the file manager
      _refreshMediaStore(filePath);

      return filePath;
    } catch (e) {
      return "Error: ${e.toString()}"; // Return error message if download fails
    }
  }

  /// Ensures the file name is unique by appending a counter if a file with the same name already exists.
  /// Prevents overwriting existing files in the Downloads directory.
  Future<String> _getUniqueFilePath(String fileName) async {
    String nameWithoutExt = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
    String extension = fileName.contains('.')
        ? fileName.substring(fileName.lastIndexOf('.'))
        : '';

    String filePath = '${downloadDir.path}/$fileName';
    int counter = 1;

    // Check if the file already exists, and if so, append a counter to the file name
    while (await File(filePath).exists()) {
      filePath = '${downloadDir.path}/$nameWithoutExt ($counter)$extension';
      counter++;
    }

    return filePath;
  }

  /// Exports raw byte data (e.g., from PDF or Excel generation) to the Downloads folder.
  /// Returns the saved file path if successful, or an error message on failure.
  Future<String> exportToDownload(Uint8List bytes, String fileName) async {
    try {
      String filePath = await _getUniqueFilePath(fileName);

      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);

      // Refresh the media store to make the file visible in the file manager
      _refreshMediaStore(filePath);

      return filePath;
    } catch (e) {
      return "Error: ${e.toString()}"; // Return error message if download fails
    }
  }

  /// Triggers the Android media scanner so the newly saved file becomes visible in file managers and galleries.
  void _refreshMediaStore(String filePath) {
    const MethodChannel('com.example.automark/media_scanner')
        .invokeMethod('scanFile', {'path': filePath});
  }
}
