import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_event.dart';
import '../../data/salon_sub_models.dart';

class ScheduleEditorSection extends StatefulWidget {
  final List<ScheduleDayItem> schedule;
  const ScheduleEditorSection({super.key, required this.schedule});

  @override
  State<ScheduleEditorSection> createState() => _ScheduleEditorSectionState();
}

class _ScheduleEditorSectionState extends State<ScheduleEditorSection> {
  static const _days = ['Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  late List<ScheduleDayItem> _items;

  @override
  void initState() {
    super.initState();
    _items = _days.map((d) {
      final found = widget.schedule.where((e) => e.day == d).toList();
      return found.isNotEmpty ? found.first : ScheduleDayItem(day: d, isOpen: d != 'Friday', openTime: '09:30 AM', closeTime: '10:00 PM');
    }).toList();
  }

  Future<void> _pickTime(int i, {required bool isOpen}) async {
    final cur = _items[i];
    final initial = AppFormatters.parseTime(isOpen ? cur.openTime : cur.closeTime);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: '${AppFormatters.dayBn(cur.day)} — ${isOpen ? "খোলার সময়" : "বন্ধের সময়"}',
      cancelText: 'বাতিল',
      confirmText: 'সেট করুন',
    );
    if (picked == null || !mounted) return;
    final formatted = AppFormatters.formatTime(picked);
    setState(() {
      _items[i] = ScheduleDayItem(
        day: cur.day,
        isOpen: cur.isOpen,
        openTime: isOpen ? formatted : cur.openTime,
        closeTime: isOpen ? cur.closeTime : formatted,
      );
    });
  }

  Widget _timeChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(label, style: const TextStyle(color: AppColors.accent, fontSize: 10.5, fontWeight: FontWeight.w600)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('সাপ্তাহিক সময়সূচি (খোলা/বন্ধ)', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...List.generate(_items.length, (i) {
            final item = _items[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(child: Text(AppFormatters.dayBn(item.day), style: const TextStyle(color: AppColors.ink, fontSize: 12, fontWeight: FontWeight.w600))),
                  if (item.isOpen) ...[
                    _timeChip(item.openTime, () => _pickTime(i, isOpen: true)),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 3), child: Text('–', style: TextStyle(color: AppColors.muted, fontSize: 11))),
                    _timeChip(item.closeTime, () => _pickTime(i, isOpen: false)),
                  ] else
                    const Text('বন্ধ', style: TextStyle(color: AppColors.dangerText, fontSize: 11, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  AppSwitch(
                    value: item.isOpen,
                    onChanged: (v) => setState(() => _items[i] = ScheduleDayItem(day: item.day, isOpen: v, openTime: item.openTime, closeTime: item.closeTime)),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          AppButton(
            label: 'সময়সূচি সেভ করুন',
            variant: AppButtonVariant.outline,
            compact: true,
            fullWidth: true,
            onPressed: () => context.read<SalonSettingsBloc>().add(SalonSettingsUpdated({'schedule': _items.map((e) => e.toJson()).toList()})),
          ),
        ],
      ),
    );
  }
}
