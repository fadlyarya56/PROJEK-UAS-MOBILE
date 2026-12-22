import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controller GetX untuk mengatur mode tema aplikasi (Gelap / Terang).
///
/// Default menggunakan mode gelap modern agar nyaman di mata.
class ThemeController extends GetxController {
  final Rx<ThemeMode> themeMode = ThemeMode.dark.obs;

  bool get isDark => themeMode.value == ThemeMode.dark;

  void toggleTheme() {
    final nextMode = isDark ? ThemeMode.light : ThemeMode.dark;
    themeMode.value = nextMode;
    Get.changeThemeMode(nextMode);
  }
}
