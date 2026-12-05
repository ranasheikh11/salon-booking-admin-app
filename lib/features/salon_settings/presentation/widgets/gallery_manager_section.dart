import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../../../core/services/image_upload_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_event.dart';
import '../../data/salon_settings_repository.dart';
import '../../data/salon_sub_models.dart';

class GalleryManagerSection extends StatefulWidget {
  final List<GalleryImageItem> gallery;
  const GalleryManagerSection({super.key, required this.gallery});

  @override
  State<GalleryManagerSection> createState() => _GalleryManagerSectionState();
}

class _GalleryManagerSectionState extends State<GalleryManagerSection> {
  final _captionCtrl = TextEditingController();
  bool _uploading = false;

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final img = await ImageUploadHelper.pickAndUpload(
      context: context,
      maxWidth: 1200,
      maxHeight: 1200,
      quality: 75,
      aspectPresets: const [
        CropAspectRatioPreset.ratio16x9,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.square,
        CropAspectRatioPreset.original,
      ],
      uploadFn: context.read<SalonSettingsRepository>().uploadPhoto,
      onLoadingChanged: (v) => setState(() => _uploading = v),
    );
    if (img != null && mounted) {
      final cap = _captionCtrl.text.trim();
      context.read<SalonSettingsBloc>().add(SalonGalleryAdded(
            url: img.url,
            publicId: img.publicId,
            caption: cap.isEmpty ? 'স্টুডিও গ্যালারি' : cap,
          ));
      _captionCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('স্টাইল ও গ্যালারি ছবি', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700))),
              AppButton(label: '+ ছবি যোগ', compact: true, loading: _uploading, onPressed: _addPhoto),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(controller: _captionCtrl, label: 'ছবির ক্যাপশন (ঐচ্ছিক)', hint: 'যেমন: ভিআইপি সিট বা স্কিন ফেড'),
          const SizedBox(height: 12),
          if (widget.gallery.isEmpty)
            const Text('এখনো গ্যালারিতে কোনো ছবি নেই।', style: TextStyle(color: AppColors.muted, fontSize: 12))
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.gallery.map((g) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(g.url, width: 88, height: 88, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox(width: 88, height: 88)),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () async {
                          final ok = await AppConfirmDialog.show(context, title: 'ছবি ডিলিট?', message: 'গ্যালারি থেকে ছবিটি মুছে ফেলতে চান?');
                          if (ok && context.mounted) {
                            context.read<SalonSettingsBloc>().add(SalonGalleryRemoved(g.publicId));
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                          child: const Icon(Icons.close, color: AppColors.dangerText, size: 14),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
