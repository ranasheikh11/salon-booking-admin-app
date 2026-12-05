import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, outline, danger }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final bool fullWidth;
  final bool compact;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.fullWidth = false,
    this.compact = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    final bg = _bgColor();
    final fg = _fgColor();
    final border = _borderColor();

    final child = ElevatedButton(
      onPressed: disabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg.withValues(alpha: 0.45),
        disabledForegroundColor: fg.withValues(alpha: 0.7),
        elevation: 0,
        minimumSize: Size(0, compact ? 32 : 38),
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 6 : 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(color: border),
        ),
      ),
      child: loading
          ? SizedBox(
              height: 15,
              width: 15,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: compact ? 14 : 16), const SizedBox(width: 6)],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: compact ? 11.5 : 12.5),
                  ),
                ),
              ],
            ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: child) : child;
  }

  Color _bgColor() => switch (variant) {
        AppButtonVariant.primary => AppColors.accent,
        AppButtonVariant.secondary => AppColors.card,
        AppButtonVariant.outline => Colors.transparent,
        AppButtonVariant.danger => AppColors.dangerBg,
      };

  Color _fgColor() => switch (variant) {
        AppButtonVariant.primary => AppColors.accentInk,
        AppButtonVariant.danger => AppColors.dangerText,
        _ => AppColors.ink,
      };

  Color _borderColor() => switch (variant) {
        AppButtonVariant.primary => AppColors.accent,
        AppButtonVariant.danger => AppColors.dangerBorder,
        _ => AppColors.border,
      };
}
