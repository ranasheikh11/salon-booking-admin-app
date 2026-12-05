import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../../../core/services/image_upload_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/photo_picker_row.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_event.dart';
import '../../data/salon_settings_model.dart';
import '../../data/salon_settings_repository.dart';

class CoverStyleSection extends StatefulWidget {
  final SalonSettingsModel salon;
  const CoverStyleSection({super.key, required this.salon});

  @override
  State<CoverStyleSection> createState() => _CoverStyleSectionState();
}

class _CoverStyleSectionState extends State<CoverStyleSection> {
  late final _titleCtrl = TextEditingController(text: widget.salon.styleShowcase.title);
  late final _subCtrl = TextEditingController(text: widget.salon.styleShowcase.subtitle);
  bool _uploadingCover = false;
  bool _uploadingWhy = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subCtrl.dispose();
    super.dispose();
  }

  Future<void> _updatePhoto({required bool isCover}) async {
    final img = await ImageUploadHelper.pickAndUpload(
      context: context,
      maxWidth: 1200,
      maxHeight: 900,
      quality: 75,
      aspectPresets: const [CropAspectRatioPreset.ratio16x9, CropAspectRatioPreset.ratio4x3, CropAspectRatioPreset.original],
      uploadFn: context.read<SalonSettingsRepository>().uploadPhoto,
      onLoadingChanged: (v) => setState(() => isCover ? _uploadingCover = v : _uploadingWhy = v),
    );
    if (img == null || !mounted) return;
    final payload = isCover
        ? {'coverUrl': img.url, 'coverPublicId': img.publicId}
        : {'whyChooseUs': {'imageUrl': img.url, 'imagePublicId': img.publicId}};
    context.read<SalonSettingsBloc>().add(SalonSettingsUpdated(payload));
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('দোকানের কভার ও স্টাইল-গ্যালারি', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          const Text('ওয়েবসাইটের প্রধান কভার ছবি ও স্টাইল সেকশন এখান থেকে বদলান', style: TextStyle(color: AppColors.muted, fontSize: 11)),
          const SizedBox(height: 12),
          PhotoPickerRow(
            imageUrl: widget.salon.coverUrl,
            buttonLabel: 'দোকানের কভার ছবি বদলান',
            fallbackIcon: Icons.storefront_outlined,
            uploading: _uploadingCover,
            onPick: () => _updatePhoto(isCover: true),
          ),
          const SizedBox(height: 10),
          PhotoPickerRow(
            imageUrl: widget.salon.whyChooseUs.imageUrl,
            buttonLabel: 'কেন বেছে নেবেন সেকশনের ছবি',
            fallbackIcon: Icons.auto_awesome_outlined,
            uploading: _uploadingWhy,
            onPick: () => _updatePhoto(isCover: false),
          ),
          const SizedBox(height: 12),
          AppTextField(controller: _titleCtrl, label: 'স্টাইল ও গ্যালারি শিরোনাম'),
          const SizedBox(height: 10),
          AppTextField(controller: _subCtrl, label: 'স্টাইল ও গ্যালারি বিবরণ', maxLines: 2),
          const SizedBox(height: 12),
          AppButton(
            label: 'স্টাইল শিরোনাম সেভ করুন',
            variant: AppButtonVariant.outline,
            compact: true,
            fullWidth: true,
            onPressed: () {
              context.read<SalonSettingsBloc>().add(SalonSettingsUpdated({
                    'styleShowcase': {'title': _titleCtrl.text.trim(), 'subtitle': _subCtrl.text.trim()},
                  }));
            },
          ),
        ],
      ),
    );
  }
}
