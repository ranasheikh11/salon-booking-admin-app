import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_admin/core/network/network_caller.dart';
import 'package:salon_admin/core/network/token_storage.dart';
import 'package:salon_admin/core/services/image_upload_helper.dart';
import 'package:salon_admin/features/barbers/data/barber_repository.dart';
import 'network_and_models_test.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ImageUploadHelper picks via sheet, crops, compresses to webp and uploads', (tester) async {
    String? uploadedFileName;
    String? uploadedMimeType;
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/v1'));
    dio.httpClientAdapter = FakeAdapter((req) async {
      if (req.path == '/upload/image') {
        final form = req.data as FormData;
        uploadedFileName = form.files.first.value.filename;
        uploadedMimeType = form.files.first.value.contentType?.mimeType;
        return jsonRes({'success': true, 'data': {'url': 'https://res.cloudinary.com/demo/b.webp', 'publicId': 'salon-booking/barbers/b'}});
      }
      return jsonRes({'success': true, 'data': {}});
    });
    final repo = BarberRepository(NetworkCaller(dio: dio, tokenStorage: TokenStorage()));
    UploadedImageResult? result;
    var loadingStates = <bool>[];

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () async {
              result = await ImageUploadHelper.pickAndUpload(
                context: ctx,
                uploadFn: repo.uploadPhoto,
                onLoadingChanged: loadingStates.add,
                customPick: (_) async => XFile('dummy_picked.jpg'),
                customCrop: (p, _, _, _) async => p,
                customCompress: (_, _, _, _) async => Uint8List.fromList([1, 2, 3, 4]),
              );
            },
            child: const Text('Pick'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(find.text('গ্যালারি থেকে'), findsOneWidget);
    expect(find.text('ক্যামেরা দিয়ে ছবি তুলুন'), findsOneWidget);

    await tester.tap(find.text('গ্যালারি থেকে'));
    await tester.pumpAndSettle();

    expect(result?.url, 'https://res.cloudinary.com/demo/b.webp');
    expect(result?.publicId, 'salon-booking/barbers/b');
    expect(uploadedFileName?.endsWith('.webp'), isTrue);
    expect(uploadedMimeType, 'image/webp');
    expect(loadingStates, [true, false]);
  });

  testWidgets('ImageUploadHelper shows error snackbar when upload fails and stops safely on cancel', (tester) async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/v1'));
    dio.httpClientAdapter = FakeAdapter((req) async {
      return jsonRes({'success': false, 'message': 'Upload failed'}, status: 400);
    });
    final repo = BarberRepository(NetworkCaller(dio: dio, tokenStorage: TokenStorage()));
    UploadedImageResult? result = const UploadedImageResult(url: 'old', publicId: 'old');

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => Column(
            children: [
              ElevatedButton(
                onPressed: () async {
                  result = await ImageUploadHelper.pickAndUpload(
                    context: ctx,
                    source: ImageSource.gallery,
                    uploadFn: repo.uploadPhoto,
                    customPick: (_) async => XFile('picked.jpg'),
                    customCrop: (_, _, _, _) async => null,
                  );
                },
                child: const Text('CancelCrop'),
              ),
              ElevatedButton(
                onPressed: () async {
                  result = await ImageUploadHelper.pickAndUpload(
                    context: ctx,
                    source: ImageSource.camera,
                    uploadFn: repo.uploadPhoto,
                    customPick: (_) async => XFile('picked.jpg'),
                    customCrop: (p, _, _, _) async => p,
                    customCompress: (_, _, _, _) async => Uint8List.fromList([9, 8]),
                  );
                },
                child: const Text('FailUpload'),
              ),
            ],
          ),
        ),
      ),
    ));

    await tester.tap(find.text('CancelCrop'));
    await tester.pumpAndSettle();
    expect(result, isNull);

    await tester.tap(find.text('FailUpload'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.text('Upload failed'), findsOneWidget);
  });
}
