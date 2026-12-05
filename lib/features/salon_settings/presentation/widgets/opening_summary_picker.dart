import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';

/// Lets the admin pick open weekdays and open/close times via TimePicker
/// and automatically builds a clean Bangla openingSummary string.
class OpeningSummaryPicker extends StatefulWidget {
  final TextEditingController controller;
  const OpeningSummaryPicker({super.key, required this.controller});

  @override
  State<OpeningSummaryPicker> createState() => _OpeningSummaryPickerState();
}

class _OpeningSummaryPickerState extends State<OpeningSummaryPicker> {
  static const _shortDays = AppFormatters.shortDaysBn;
  final Set<int> _openIdx = {};
  TimeOfDay _openTime = const TimeOfDay(hour: 9, minute: 30);
  TimeOfDay _closeTime = const TimeOfDay(hour: 22, minute: 0);

  @override
  void initState() {
    super.initState();
    final t = widget.controller.text;
    _openIdx.addAll(AppFormatters.parseOpenDayIndices(t));
    final tm = RegExp(r'(\d{1,2}:\d{2}\s*(?:AM|PM))\s*[–-]\s*(\d{1,2}:\d{2}\s*(?:AM|PM))', caseSensitive: false).firstMatch(t);
    if (tm != null) {
      _openTime = AppFormatters.parseTime(tm.group(1)!, _openTime);
      _closeTime = AppFormatters.parseTime(tm.group(2)!, _closeTime);
    }
  }

  String _formatDays() {
    if (_openIdx.length == 7) return 'প্রতিদিন';
    if (_openIdx.isEmpty) return 'সাপ্তাহিক বন্ধ';
    final sorted = _openIdx.toList()..sort();
    final isContiguous = sorted.last - sorted.first + 1 == sorted.length;
    if (isContiguous && sorted.length >= 2) {
      return '${_shortDays[sorted.first]}–${_shortDays[sorted.last]}';
    }
    return sorted.map((i) => _shortDays[i]).join(', ');
  }

  void _syncText() {
    final days = _formatDays();
    final timeRange = '${AppFormatters.formatTime(_openTime)} – ${AppFormatters.formatTime(_closeTime)}';
    widget.controller.text = _openIdx.isEmpty ? days : '$days $timeRange';
    setState(() {});
  }

  Future<void> _pickTime({required bool isOpen}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpen ? _openTime : _closeTime,
      helpText: isOpen ? 'খোলার সময় বাছাই করুন' : 'বন্ধের সময় বাছাই করুন',
      cancelText: 'বাতিল',
      confirmText: 'সেট করুন',
    );
    if (picked == null || !mounted) return;
    setState(() => isOpen ? _openTime = picked : _closeTime = picked);
    _syncText();
  }

  Widget _timeBtn(String label, TimeOfDay time, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
          child: Row(
            children: [
              const Icon(Icons.access_time, size: 15, color: AppColors.accent),
              const SizedBox(width: 6),
              Expanded(child: Text('$label: ${AppFormatters.formatTime(time)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 11, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('সময়সূচি সারাংশ (দিন ও সময় বাছাই)', style: TextStyle(color: AppColors.ink, fontSize: 11.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(spacing: 5, runSpacing: 5, children: List.generate(_shortDays.length, (i) {
          final active = _openIdx.contains(i);
          return GestureDetector(
            onTap: () { active ? _openIdx.remove(i) : _openIdx.add(i); _syncText(); },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(color: active ? AppColors.accent : AppColors.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: active ? AppColors.accent : AppColors.border)),
              child: Text(_shortDays[i], style: TextStyle(color: active ? AppColors.accentInk : AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          );
        })),
        const SizedBox(height: 8),
        Row(children: [_timeBtn('খোলা', _openTime, () => _pickTime(isOpen: true)), const SizedBox(width: 8), _timeBtn('বন্ধ', _closeTime, () => _pickTime(isOpen: false))]),
        if (widget.controller.text.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('প্রিভিউ: ${widget.controller.text}', style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ],
    );
  }
}
