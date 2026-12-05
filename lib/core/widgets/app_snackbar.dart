import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AppSnackType { success, error, info }

class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackType type = AppSnackType.info,
  }) {
    if (message.trim().isEmpty) return;

    final (bg, fg, icon) = switch (type) {
      AppSnackType.success => (AppColors.successBg, AppColors.successText, Icons.check_circle_outline),
      AppSnackType.error => (AppColors.dangerBg, AppColors.dangerText, Icons.error_outline),
      AppSnackType.info => (AppColors.card, AppColors.ink, Icons.info_outline),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: bg,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: fg.withValues(alpha: 0.35)),
          ),
          content: Row(
            children: [
              Icon(icon, color: fg, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
