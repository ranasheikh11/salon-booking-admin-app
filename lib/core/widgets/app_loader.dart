import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppLoader extends StatelessWidget {
  final String label;
  final bool fullScreen;

  const AppLoader({
    super.key,
    this.label = 'লোড হচ্ছে...',
    this.fullScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2.5),
        if (label.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        ],
      ],
    );

    if (fullScreen) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: content),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(child: content),
    );
  }
}
