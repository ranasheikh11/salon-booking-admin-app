import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Compact polished toggle switch with an inline loading spinner in the thumb.
class AppSwitch extends StatelessWidget {
  final bool value;
  final bool loading;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({
    super.key,
    required this.value,
    this.loading = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final trackColor = value ? AppColors.accent : AppColors.surface;
    final borderColor = value ? AppColors.accent : AppColors.border;
    final thumbColor = value ? AppColors.accentInk : AppColors.muted;
    final spinnerColor = value ? AppColors.accent : AppColors.ink;

    return Semantics(
      toggled: value,
      enabled: !loading && onChanged != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: (loading || onChanged == null) ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: 38,
            height: 22,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: trackColor.withValues(alpha: loading ? 0.78 : 1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: thumbColor,
                  shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2, offset: Offset(0, 1))],
                ),
                child: loading
                    ? Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: CircularProgressIndicator(strokeWidth: 1.7, color: spinnerColor),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
