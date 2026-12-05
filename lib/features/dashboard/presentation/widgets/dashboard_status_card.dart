import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../salon_settings/data/salon_settings_model.dart';

class DashboardStatusCard extends StatelessWidget {
  final SalonSettingsModel? salon;
  final bool loading;
  final void Function(String status, String breakNote) onChangeStatus;

  const DashboardStatusCard({
    super.key,
    required this.salon,
    required this.loading,
    required this.onChangeStatus,
  });

  @override
  Widget build(BuildContext context) {
    final current = salon?.status ?? 'open';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      salon?.name ?? 'সেলুন স্টুডিও',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'দোকানের বর্তমান অবস্থা পরিবর্তন করুন',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(status: current),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _statusChip(context, 'open', 'খোলা', current == 'open'),
              const SizedBox(width: 8),
              _statusChip(context, 'break', 'বিরতি', current == 'break'),
              const SizedBox(width: 8),
              _statusChip(context, 'closed', 'বন্ধ', current == 'closed'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, String value, String label, bool active) {
    return Expanded(
      child: InkWell(
        onTap: loading ? null : () => value == 'break' ? _askBreakNote(context) : onChangeStatus(value, ''),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.accent : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? AppColors.accent : AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: active ? AppColors.accentInk : AppColors.ink, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Future<void> _askBreakNote(BuildContext context) async {
    final ctrl = TextEditingController(text: salon?.breakNote ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('বিরতির কারণ (ঐচ্ছিক)', style: TextStyle(color: AppColors.ink, fontSize: 14.5, fontWeight: FontWeight.w700)),
        content: AppTextField(controller: ctrl, label: 'নোট', hint: 'যেমন: নামাজের বিরতি ২০ মিনিট'),
        actions: [
          AppButton(label: 'বাতিল', compact: true, variant: AppButtonVariant.outline, onPressed: () => Navigator.pop(ctx, false)),
          AppButton(label: 'আপডেট', compact: true, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (ok == true) onChangeStatus('break', ctrl.text.trim());
    ctrl.dispose();
  }
}
