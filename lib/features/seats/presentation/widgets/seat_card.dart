import 'package:flutter/material.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/widgets/app_card.dart';
import 'package:salon_admin/core/widgets/segmented_status_bar.dart';
import 'package:salon_admin/core/widgets/status_pill.dart';
import '../../data/seat_model.dart';

class SeatCard extends StatelessWidget {
  final SeatModel seat;
  final ValueChanged<String> onStatusChange;
  final VoidCallback onDelete;

  const SeatCard({
    super.key,
    required this.seat,
    required this.onStatusChange,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.event_seat_outlined, color: AppColors.accent, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(seat.label, style: const TextStyle(color: AppColors.ink, fontSize: 13.5, fontWeight: FontWeight.w700)),
                    Text(
                      seat.barberName.isEmpty ? 'স্টাইলিস্ট নির্ধারিত নয়' : 'স্টাইলিস্ট: ${seat.barberName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              StatusPill(status: seat.status),
              const SizedBox(width: 4),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.dangerText, size: 17),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SegmentedStatusBar(
            selected: seat.status,
            options: const [
              StatusSegmentOption('available', 'ফ্রি'),
              StatusSegmentOption('occupied', 'ব্যস্ত'),
              StatusSegmentOption('maintenance', 'মেরামত'),
            ],
            onSelected: onStatusChange,
          ),
        ],
      ),
    );
  }
}
