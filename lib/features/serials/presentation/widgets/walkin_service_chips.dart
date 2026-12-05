import 'package:flutter/material.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/utils/formatters.dart';
import '../../../services/data/service_model.dart';

class WalkinServiceChips extends StatelessWidget {
  final List<ServiceModel> services;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  const WalkinServiceChips({
    super.key,
    required this.services,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: services.map((s) {
        final picked = selectedIds.contains(s.id);
        return GestureDetector(
          onTap: () => onToggle(s.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: picked ? AppColors.accent.withValues(alpha: 0.16) : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: picked ? AppColors.accent : AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (picked) ...[const Icon(Icons.check_circle, size: 14, color: AppColors.accent), const SizedBox(width: 5)],
                Flexible(
                  child: Text(
                    '${s.name} • ${AppFormatters.price(s.price)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: picked ? AppColors.accent : AppColors.ink, fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
