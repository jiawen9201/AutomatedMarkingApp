// File: theme_service.dart
// Manages app theme mode using GetStorage for persistence and GetX for dynamic theme switching.
// Supports toggling between Light, Dark, and System themes.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeService {
  final _box = GetStorage(); // Persistent storage to save theme preference
  final _key = 'themeMode'; // Key used to store/retrieve the theme mode

  /// Retrieves the saved theme mode from storage.
  ///
  /// - Returns ThemeMode.dark, ThemeMode.light, or ThemeMode.system based on the stored value.
  /// - Defaults to ThemeMode.system if no preference is saved.
  ThemeMode get theme {
    String? savedTheme = _box.read(_key); // Read theme mode from storage
    switch (savedTheme) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  /// Switches the app theme to the selected [mode].
  ///
  /// - [mode]: A string ('light', 'dark', or 'system') representing the desired theme.
  /// - Saves the selected mode in persistent storage and updates the app's theme dynamically.
  void switchTheme(String mode) {
    _box.write(_key, mode); // Save user choice to storage

    switch (mode) {
      case 'light':
        Get.changeThemeMode(ThemeMode.light); // Apply light theme
        break;
      case 'dark':
        Get.changeThemeMode(ThemeMode.dark); // Apply dark theme
        break;
      default:
        Get.changeThemeMode(ThemeMode.system); // Apply system theme
        break;
    }
  }
}
