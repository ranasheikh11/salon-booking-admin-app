import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class NetworkAvatar extends StatelessWidget {
  final String imageUrl;
  final IconData fallbackIcon;
  final double size;
  final double radius;

  const NetworkAvatar({
    super.key,
    required this.imageUrl,
    this.fallbackIcon = Icons.person_outline,
    this.size = 52,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(fallbackIcon, color: AppColors.accent, size: size * 0.45),
    );

    if (imageUrl.trim().isEmpty) return box;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => box,
      ),
    );
  }
}
