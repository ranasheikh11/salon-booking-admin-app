import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_event.dart';
import '../../data/salon_showcase_models.dart';

class WhyChooseUsForm extends StatefulWidget {
  final WhyChooseUsModel info;
  const WhyChooseUsForm({super.key, required this.info});

  @override
  State<WhyChooseUsForm> createState() => _WhyChooseUsFormState();
}

class _WhyChooseUsFormState extends State<WhyChooseUsForm> {
  late final _badgeCtrl = TextEditingController(text: widget.info.badge);
  late final _titleCtrl = TextEditingController(text: widget.info.title);
  late final _descCtrl = TextEditingController(text: widget.info.description);
  late final _highCtrl = TextEditingController(text: widget.info.highlights.join('\n'));
  late final _q1Ctrl = TextEditingController(text: widget.info.quoteTitle);
  late final _q2Ctrl = TextEditingController(text: widget.info.quoteHighlight);

  @override
  void dispose() {
    for (final c in [_badgeCtrl, _titleCtrl, _descCtrl, _highCtrl, _q1Ctrl, _q2Ctrl]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('কেন আমাদের বেছে নেবেন (টেক্সট)', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          AppTextField(controller: _badgeCtrl, label: 'ব্যাজ লেখা'),
          const SizedBox(height: 8),
          AppTextField(controller: _titleCtrl, label: 'শিরোনাম'),
          const SizedBox(height: 8),
          AppTextField(controller: _descCtrl, label: 'বিবরণ', maxLines: 2),
          const SizedBox(height: 8),
          AppTextField(controller: _highCtrl, label: 'মূল পয়েন্ট (প্রতি লাইনে ১টি)', maxLines: 3),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: AppTextField(controller: _q1Ctrl, label: 'ছবির কোট লাইন ১')),
              const SizedBox(width: 8),
              Expanded(child: AppTextField(controller: _q2Ctrl, label: 'ছবির কোট লাইন ২')),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'বৈশিষ্ট্য তথ্য সেভ করুন',
            variant: AppButtonVariant.outline,
            compact: true,
            fullWidth: true,
            onPressed: () {
              final highlights = _highCtrl.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              context.read<SalonSettingsBloc>().add(SalonSettingsUpdated({
                    'whyChooseUs': {
                      'badge': _badgeCtrl.text.trim(),
                      'title': _titleCtrl.text.trim(),
                      'description': _descCtrl.text.trim(),
                      'highlights': highlights,
                      'quoteTitle': _q1Ctrl.text.trim(),
                      'quoteHighlight': _q2Ctrl.text.trim(),
                    },
                  }));
            },
          ),
        ],
      ),
    );
  }
}
