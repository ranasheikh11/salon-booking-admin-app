import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/services/image_upload_helper.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/utils/validators.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_text_field.dart';
import 'package:salon_admin/core/widgets/photo_picker_row.dart';
import '../../bloc/barber_bloc.dart';
import '../../bloc/barber_event.dart';
import '../../data/barber_model.dart';
import '../../data/barber_repository.dart';

class BarberFormSheet extends StatefulWidget {
  final BarberModel? barber;
  const BarberFormSheet({super.key, this.barber});

  static Future<void> show(BuildContext context, {BarberModel? barber}) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.card,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => BarberFormSheet(barber: barber),
      );

  @override
  State<BarberFormSheet> createState() => _BarberFormSheetState();
}

class _BarberFormSheetState extends State<BarberFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.barber?.name ?? '');
  late final _phoneCtrl = TextEditingController(text: widget.barber?.phone ?? '');
  late final _specCtrl = TextEditingController(text: widget.barber?.specialty ?? 'হেয়ার কাট ও দাড়ি সেট');
  late final _expCtrl = TextEditingController(text: (widget.barber?.experienceYears ?? 2).toString());
  late final _bioCtrl = TextEditingController(text: widget.barber?.bio ?? '');
  late String _photoUrl = widget.barber?.photoUrl ?? '';
  late String _photoPublicId = widget.barber?.photoPublicId ?? '';
  bool _uploading = false;

  @override
  void dispose() {
    for (final c in [_nameCtrl, _phoneCtrl, _specCtrl, _expCtrl, _bioCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    final img = await ImageUploadHelper.pickAndUpload(
      context: context,
      uploadFn: context.read<BarberRepository>().uploadPhoto,
      onLoadingChanged: (v) => setState(() => _uploading = v),
    );
    if (img != null && mounted) {
      setState(() {
        _photoUrl = img.url;
        _photoPublicId = img.publicId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.barber == null ? 'নতুন স্টাইলিস্ট যোগ' : 'স্টাইলিস্ট আপডেট', style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              PhotoPickerRow(imageUrl: _photoUrl, buttonLabel: 'ছবি সিলেক্ট করুন', uploading: _uploading, onPick: _pickAndUpload),
              const SizedBox(height: 12),
              AppTextField(controller: _nameCtrl, label: 'নাম', validator: (v) => AppValidators.requiredText(v, 'নাম', minLength: 2)),
              const SizedBox(height: 10),
              AppTextField(controller: _phoneCtrl, label: 'মোবাইল (ঐচ্ছিক)', keyboardType: TextInputType.phone, validator: (v) => AppValidators.bdPhone(v, optional: true)),
              const SizedBox(height: 10),
              AppTextField(controller: _specCtrl, label: 'দক্ষতা / স্পেশালিটি', validator: (v) => AppValidators.requiredText(v, 'দক্ষতা', minLength: 2)),
              const SizedBox(height: 10),
              AppTextField(controller: _expCtrl, label: 'অভিজ্ঞতা (বছর)', keyboardType: TextInputType.number, validator: (v) => AppValidators.positiveNumber(v, 'অভিজ্ঞতা')),
              const SizedBox(height: 10),
              AppTextField(controller: _bioCtrl, label: 'সংক্ষিপ্ত বিবরণ (ঐচ্ছিক)', maxLines: 2),
              const SizedBox(height: 16),
              AppButton(
                label: 'সেভ করুন',
                fullWidth: true,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  context.read<BarberBloc>().add(BarberSaved(id: widget.barber?.id, payload: {
                        'name': _nameCtrl.text.trim(),
                        'phone': _phoneCtrl.text.trim(),
                        'specialty': _specCtrl.text.trim(),
                        'experienceYears': int.tryParse(_expCtrl.text.trim()) ?? 1,
                        'bio': _bioCtrl.text.trim(),
                        'photoUrl': _photoUrl,
                        'photoPublicId': _photoPublicId,
                      }));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
