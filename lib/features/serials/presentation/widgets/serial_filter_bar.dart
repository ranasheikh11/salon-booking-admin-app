import 'package:flutter/material.dart';
import 'package:salon_admin/core/theme/app_colors.dart';

class SerialFilterBar extends StatelessWidget {
  final String activeFilter;
  final ValueChanged<String> onSelect;

  const SerialFilterBar({super.key, required this.activeFilter, required this.onSelect});

  static const _filters = [
    ('', 'সব'),
    ('waiting', 'অপেক্ষায়'),
    ('in_seat', 'সিটে'),
    ('completed', 'সম্পন্ন'),
    ('cancelled', 'বাতিল'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Row(
        children: _filters.map((f) {
          final active = activeFilter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 7),
            child: GestureDetector(
              onTap: () => onSelect(f.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? AppColors.accent : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: active ? AppColors.accent : AppColors.border),
                ),
                child: Text(
                  f.$2,
                  style: TextStyle(
                    color: active ? AppColors.accentInk : AppColors.muted,
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
