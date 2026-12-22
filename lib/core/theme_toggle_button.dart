import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/theme_controller.dart';

/// Tombol ikon untuk mengganti mode Gelap / Terang secara langsung.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ThemeController>()) {
      return const SizedBox.shrink();
    }

    final controller = Get.find<ThemeController>();
    return Obx(
      () => IconButton(
        tooltip: controller.isDark
            ? 'Ganti ke Mode Terang'
            : 'Ganti ke Mode Gelap',
        icon: Icon(
          controller.isDark
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
        ),
        onPressed: controller.toggleTheme,
      ),
    );
  }
}
