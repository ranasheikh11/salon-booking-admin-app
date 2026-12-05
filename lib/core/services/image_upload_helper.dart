import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../network/network_response.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/image_source_sheet.dart';

class UploadedImageResult {
  final String url;
  final String publicId;
  const UploadedImageResult({required this.url, required this.publicId});
}

typedef UploadImageFn = Future<NetworkResponse<Map<String, dynamic>>> Function(Uint8List bytes, String fileName);
typedef PickFileFn = Future<XFile?> Function(ImageSource source);
typedef CropFileFn = Future<String?> Function(String path, List<CropAspectRatioPreset> presets, int maxW, int maxH);
typedef CompressBytesFn = Future<Uint8List?> Function(String path, int maxW, int maxH, int quality);

/// Reusable pipeline: Pick (Gallery/Camera) -> Crop -> Compress (WebP) -> Upload.
class ImageUploadHelper {
  ImageUploadHelper._();

  static Future<UploadedImageResult?> pickAndUpload({
    required BuildContext context,
    required UploadImageFn uploadFn,
    ValueChanged<bool>? onLoadingChanged,
    ImageSource? source,
    int maxWidth = 900,
    int maxHeight = 900,
    int quality = 72,
    List<CropAspectRatioPreset> aspectPresets = const [
      CropAspectRatioPreset.square,
      CropAspectRatioPreset.ratio4x3,
      CropAspectRatioPreset.original,
    ],
    PickFileFn? customPick,
    CropFileFn? customCrop,
    CompressBytesFn? customCompress,
  }) async {
    final chosenSource = source ?? await ImageSourceSheet.show(context);
    if (chosenSource == null || !context.mounted) return null;

    final picked = await (customPick ?? _defaultPick)(chosenSource);
    if (picked == null || !context.mounted) return null;

    final croppedPath = await (customCrop ?? _defaultCrop)(picked.path, aspectPresets, maxWidth, maxHeight);
    if (croppedPath == null || !context.mounted) return null;

    onLoadingChanged?.call(true);
    try {
      final compressed = await (customCompress ?? _defaultCompress)(croppedPath, maxWidth, maxHeight, quality);
      final bytes = (compressed != null && compressed.isNotEmpty) ? compressed : await File(croppedPath).readAsBytes();
      final ext = (compressed != null && compressed.isNotEmpty) ? 'webp' : 'jpg';
      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.$ext';

      final res = await uploadFn(bytes, fileName);
      if (!context.mounted) return null;
      if (res.success && res.data != null) {
        return UploadedImageResult(
          url: res.data!['url']?.toString() ?? '',
          publicId: res.data!['publicId']?.toString() ?? '',
        );
      }
      AppSnackbar.show(context, message: res.message, type: AppSnackType.error);
      return null;
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.show(context, message: 'ছবি প্রসেস বা আপলোড ব্যর্থ হয়েছে', type: AppSnackType.error);
      }
      return null;
    } finally {
      if (context.mounted) onLoadingChanged?.call(false);
    }
  }

  static Future<XFile?> _defaultPick(ImageSource source) => ImagePicker().pickImage(source: source);

  static Future<String?> _defaultCrop(String path, List<CropAspectRatioPreset> presets, int maxW, int maxH) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: path,
      maxWidth: maxW * 2,
      maxHeight: maxH * 2,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'ছবি ক্রপ করুন',
          toolbarColor: AppColors.surface,
          toolbarWidgetColor: AppColors.ink,
          activeControlsWidgetColor: AppColors.accent,
          backgroundColor: AppColors.bg,
          statusBarLight: false,
          navBarLight: false,
          initAspectRatio: presets.first,
          aspectRatioPresets: presets,
          lockAspectRatio: false,
        ),
      ],
    );
    return cropped?.path;
  }

  static Future<Uint8List?> _defaultCompress(String path, int maxW, int maxH, int quality) {
    return FlutterImageCompress.compressWithFile(
      path,
      minWidth: maxW,
      minHeight: maxH,
      quality: quality,
      format: CompressFormat.webp,
    );
  }
}
