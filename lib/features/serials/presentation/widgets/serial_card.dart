import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../data/serial_model.dart';

class SerialCard extends StatelessWidget {
  final SerialModel serial;
  final VoidCallback onCallInSeat;
  final VoidCallback onComplete;
  final VoidCallback onCancel;
  final VoidCallback? onBlock;

  const SerialCard({
    super.key,
    required this.serial,
    required this.onCallInSeat,
    required this.onComplete,
    required this.onCancel,
    this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    final svcNames = serial.services.map((e) => e.name).join(', ');
    final isWaiting = serial.status == 'waiting';
    final isInSeat = serial.status == 'in_seat';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                ),
                child: Text(
                  '#${serial.serialNumber}',
                  style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serial.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${serial.customerPhone.isEmpty ? "ওয়াক-ইন" : serial.customerPhone} • ${AppFormatters.statusLabel(serial.source)}${serial.guestCount > 1 ? " • ${serial.guestCount} জন" : ""}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(status: serial.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(svcNames.isEmpty ? 'সার্ভিস' : svcNames, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Text(AppFormatters.price(serial.totalAmount), style: const TextStyle(color: AppColors.accent, fontSize: 13.5, fontWeight: FontWeight.w700)),
            ],
          ),
          if (serial.seatLabel.isNotEmpty || serial.barberName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${serial.seatLabel}${serial.barberName.isNotEmpty ? " • ${serial.barberName}" : ""}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.ink, fontSize: 12),
            ),
          ],
          if (isWaiting || isInSeat) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (isWaiting) AppButton(label: 'সিটে বসান', compact: true, onPressed: onCallInSeat),
                AppButton(
                  label: 'সম্পন্ন',
                  compact: true,
                  variant: isInSeat ? AppButtonVariant.primary : AppButtonVariant.secondary,
                  onPressed: onComplete,
                ),
                AppButton(label: 'বাতিল', compact: true, variant: AppButtonVariant.danger, onPressed: onCancel),
                if (serial.source == 'online' && onBlock != null)
                  AppButton(label: 'ব্লক', compact: true, variant: AppButtonVariant.outline, onPressed: onBlock),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
