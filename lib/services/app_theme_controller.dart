
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppThemeController {
  static final ValueNotifier<bool> isDarkMode =
      ValueNotifier<bool>(false);

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    isDarkMode.value = prefs.getBool('darkMode') ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    isDarkMode.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
  }
}
