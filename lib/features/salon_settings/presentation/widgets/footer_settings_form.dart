import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_event.dart';
import '../../data/salon_sub_models.dart';
import 'opening_summary_picker.dart';

class FooterSettingsForm extends StatefulWidget {
  final FooterSettingsModel footer;
  const FooterSettingsForm({super.key, required this.footer});

  @override
  State<FooterSettingsForm> createState() => _FooterSettingsFormState();
}

class _FooterSettingsFormState extends State<FooterSettingsForm> {
  late final TextEditingController _aboutCtrl;
  late final TextEditingController _hoursCtrl;
  late final TextEditingController _waCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _fbCtrl;
  late final TextEditingController _copyCtrl;

  @override
  void initState() {
    super.initState();
    final f = widget.footer;
    _aboutCtrl = TextEditingController(text: f.aboutText);
    _hoursCtrl = TextEditingController(text: f.openingSummary);
    _waCtrl = TextEditingController(text: f.whatsapp);
    _emailCtrl = TextEditingController(text: f.email);
    _fbCtrl = TextEditingController(text: f.facebookUrl);
    _copyCtrl = TextEditingController(text: f.copyrightText);
  }

  @override
  void dispose() {
    _aboutCtrl.dispose();
    _hoursCtrl.dispose();
    _waCtrl.dispose();
    _emailCtrl.dispose();
    _fbCtrl.dispose();
    _copyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('ওয়েবসাইট ফুটার তথ্য', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          AppTextField(controller: _aboutCtrl, label: 'পরিচিতি টেক্সট', maxLines: 2),
          const SizedBox(height: 10),
          OpeningSummaryPicker(controller: _hoursCtrl),
          const SizedBox(height: 10),
          AppTextField(controller: _waCtrl, label: 'WhatsApp নম্বর', keyboardType: TextInputType.phone),
          const SizedBox(height: 10),
          AppTextField(controller: _emailCtrl, label: 'ইমেইল (ঐচ্ছিক)', keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 10),
          AppTextField(controller: _fbCtrl, label: 'Facebook পেজ লিংক (ঐচ্ছিক)'),
          const SizedBox(height: 10),
          AppTextField(controller: _copyCtrl, label: 'কপিরাইট লেখা'),
          const SizedBox(height: 14),
          AppButton(
            label: 'ফুটার তথ্য সেভ করুন',
            compact: true,
            fullWidth: true,
            onPressed: () {
              context.read<SalonSettingsBloc>().add(SalonSettingsUpdated({
                    'footer': {
                      'aboutText': _aboutCtrl.text.trim(),
                      'openingSummary': _hoursCtrl.text.trim(),
                      'whatsapp': _waCtrl.text.trim(),
                      'email': _emailCtrl.text.trim(),
                      'facebookUrl': _fbCtrl.text.trim(),
                      'copyrightText': _copyCtrl.text.trim(),
                    },
                  }));
            },
          ),
        ],
      ),
    );
  }
}
