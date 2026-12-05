import 'package:flutter/material.dart';
import 'app_button.dart';
import 'network_avatar.dart';

class PhotoPickerRow extends StatelessWidget {
  final String imageUrl;
  final String buttonLabel;
  final IconData fallbackIcon;
  final bool uploading;
  final VoidCallback onPick;

  const PhotoPickerRow({
    super.key,
    required this.imageUrl,
    required this.buttonLabel,
    this.fallbackIcon = Icons.person_outline,
    required this.uploading,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NetworkAvatar(imageUrl: imageUrl, fallbackIcon: fallbackIcon, size: 54),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            label: uploading ? 'আপলোড হচ্ছে...' : buttonLabel,
            variant: AppButtonVariant.outline,
            loading: uploading,
            icon: Icons.photo_library_outlined,
            onPressed: onPick,
          ),
        ),
      ],
    );
  }
}
