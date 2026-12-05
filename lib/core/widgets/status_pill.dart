import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

class StatusPill extends StatelessWidget {
  final String status;
  final String? customLabel;

  const StatusPill({super.key, required this.status, this.customLabel});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _palette(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              customLabel ?? AppFormatters.statusLabel(status),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, Color) _palette(String value) => switch (value) {
        'open' || 'available' || 'in_seat' => (
            AppColors.successBg,
            AppColors.successText,
            AppColors.successBorder,
          ),
        'break' || 'busy' || 'occupied' || 'waiting' => (
            AppColors.warningBg,
            AppColors.warningText,
            AppColors.warningBorder,
          ),
        'closed' || 'cancelled' => (
            AppColors.dangerBg,
            AppColors.dangerText,
            AppColors.dangerBorder,
          ),
        _ => (AppColors.surface, AppColors.muted, AppColors.border),
      };
}
