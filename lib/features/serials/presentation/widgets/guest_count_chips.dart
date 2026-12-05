import 'package:flutter/material.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/widgets/segmented_status_bar.dart';

class GuestCountChips extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const GuestCountChips({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('কতজন সার্ভিস নেবেন', style: TextStyle(color: AppColors.ink, fontSize: 11.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        SegmentedStatusBar(
          selected: '$value',
          options: const [
            StatusSegmentOption('1', '১ জন'),
            StatusSegmentOption('2', '২ জন'),
            StatusSegmentOption('3', '৩ জন'),
            StatusSegmentOption('4', '৪ জন'),
            StatusSegmentOption('5', '৫ জন'),
          ],
          onSelected: (v) => onChanged(int.tryParse(v) ?? 1),
        ),
      ],
    );
  }
}
