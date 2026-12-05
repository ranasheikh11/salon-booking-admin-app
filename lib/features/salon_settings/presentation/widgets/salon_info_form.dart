import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_event.dart';
import '../../data/salon_settings_model.dart';

class SalonInfoForm extends StatefulWidget {
  final SalonSettingsModel salon;
  const SalonInfoForm({super.key, required this.salon});

  @override
  State<SalonInfoForm> createState() => _SalonInfoFormState();
}

class _SalonInfoFormState extends State<SalonInfoForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _tagCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addrCtrl;
  late final TextEditingController _mapCtrl;
  late final TextEditingController _facCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.salon;
    _nameCtrl = TextEditingController(text: s.name);
    _tagCtrl = TextEditingController(text: s.tagline);
    _phoneCtrl = TextEditingController(text: s.phone);
    _addrCtrl = TextEditingController(text: s.address);
    _mapCtrl = TextEditingController(text: s.mapUrl);
    _facCtrl = TextEditingController(text: s.facilities.join(', '));
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _tagCtrl, _phoneCtrl, _addrCtrl, _mapCtrl, _facCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('সেলুনের মূল তথ্য', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            AppTextField(controller: _nameCtrl, label: 'সেলুনের নাম', validator: (v) => AppValidators.requiredText(v, 'সেলুনের নাম', minLength: 2)),
            const SizedBox(height: 10),
            AppTextField(controller: _tagCtrl, label: 'ট্যাগলাইন'),
            const SizedBox(height: 10),
            AppTextField(controller: _phoneCtrl, label: 'ফোন নম্বর', keyboardType: TextInputType.phone, validator: (v) => AppValidators.requiredText(v, 'ফোন নম্বর', minLength: 6)),
            const SizedBox(height: 10),
            AppTextField(controller: _addrCtrl, label: 'ঠিকানা', validator: (v) => AppValidators.requiredText(v, 'ঠিকানা', minLength: 3)),
            const SizedBox(height: 10),
            AppTextField(controller: _mapCtrl, label: 'গুগল ম্যাপ লিংক (ঐচ্ছিক)', hint: 'https://maps.google.com/...'),
            const SizedBox(height: 10),
            AppTextField(controller: _facCtrl, label: 'সুবিধাসমূহ (কমা দিয়ে লিখুন)', hint: 'এসি, ফ্রি ওয়াই-ফাই, ওয়েটিং সোফা'),
            const SizedBox(height: 12),
            AppButton(
              label: 'সেলুনের তথ্য সেভ করুন',
              fullWidth: true,
              onPressed: () {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                final facilities = _facCtrl.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                context.read<SalonSettingsBloc>().add(SalonSettingsUpdated({
                      'name': _nameCtrl.text.trim(),
                      'tagline': _tagCtrl.text.trim(),
                      'phone': _phoneCtrl.text.trim(),
                      'address': _addrCtrl.text.trim(),
                      'mapUrl': _mapCtrl.text.trim(),
                      'facilities': facilities,
                    }));
              },
            ),
          ],
        ),
      ),
    );
  }
}
