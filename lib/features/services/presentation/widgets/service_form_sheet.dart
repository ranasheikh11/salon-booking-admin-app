import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/services/image_upload_helper.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/utils/validators.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_text_field.dart';
import 'package:salon_admin/core/widgets/photo_picker_row.dart';
import '../../bloc/service_bloc.dart';
import '../../bloc/service_event.dart';
import '../../data/service_model.dart';
import '../../data/service_repository.dart';

class ServiceFormSheet extends StatefulWidget {
  final ServiceModel? service;
  const ServiceFormSheet({super.key, this.service});

  static Future<void> show(BuildContext context, {ServiceModel? service}) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.card,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => ServiceFormSheet(service: service),
      );

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.service?.name ?? '');
  late final _catCtrl = TextEditingController(text: widget.service?.category ?? 'চুল');
  late final _priceCtrl = TextEditingController(text: widget.service != null ? widget.service!.price.toStringAsFixed(0) : '');
  late final _durCtrl = TextEditingController(text: (widget.service?.durationMinutes ?? 20).toString());
  late String _imgUrl = widget.service?.imageUrl ?? '';
  late String _imgPublicId = widget.service?.imagePublicId ?? '';
  bool _uploading = false;

  @override
  void dispose() {
    for (final c in [_nameCtrl, _catCtrl, _priceCtrl, _durCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final img = await ImageUploadHelper.pickAndUpload(
      context: context,
      uploadFn: context.read<ServiceRepository>().uploadPhoto,
      onLoadingChanged: (v) => setState(() => _uploading = v),
    );
    if (img != null && mounted) {
      setState(() {
        _imgUrl = img.url;
        _imgPublicId = img.publicId;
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
              Text(widget.service == null ? 'নতুন সার্ভিস যোগ' : 'সার্ভিস এডিট', style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              PhotoPickerRow(imageUrl: _imgUrl, buttonLabel: 'সার্ভিস ছবি', fallbackIcon: Icons.content_cut, uploading: _uploading, onPick: _pickPhoto),
              const SizedBox(height: 12),
              AppTextField(controller: _nameCtrl, label: 'সার্ভিসের নাম', validator: (v) => AppValidators.requiredText(v, 'নাম', minLength: 2)),
              const SizedBox(height: 10),
              AppTextField(controller: _catCtrl, label: 'ক্যাটাগরি', validator: (v) => AppValidators.requiredText(v, 'ক্যাটাগরি', minLength: 2)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: AppTextField(controller: _priceCtrl, label: 'দাম (৳)', keyboardType: TextInputType.number, validator: (v) => AppValidators.positiveNumber(v, 'দাম'))),
                  const SizedBox(width: 10),
                  Expanded(child: AppTextField(controller: _durCtrl, label: 'সময় (মিনিট)', keyboardType: TextInputType.number, validator: (v) => AppValidators.positiveNumber(v, 'সময়', min: 5))),
                ],
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'সেভ করুন',
                fullWidth: true,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  context.read<ServiceBloc>().add(ServiceSaved(id: widget.service?.id, payload: {
                        'name': _nameCtrl.text.trim(),
                        'category': _catCtrl.text.trim(),
                        'price': num.tryParse(_priceCtrl.text.trim()) ?? 0,
                        'durationMinutes': int.tryParse(_durCtrl.text.trim()) ?? 20,
                        'imageUrl': _imgUrl,
                        'imagePublicId': _imgPublicId,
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
