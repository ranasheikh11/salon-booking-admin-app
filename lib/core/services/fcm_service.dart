import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FcmService {
  bool _initialized = false;

  Future<bool> init() async {
    if (_initialized) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      await FirebaseMessaging.instance.requestPermission();
      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('Firebase FCM skipped/not configured yet: $e');
      return false;
    }
  }

  Future<String?> getToken() async {
    try {
      final ok = await init();
      if (!ok) return null;
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
      return null;
    }
  }

  void listenForeground(void Function(String title, String body) onMessage) {
    if (!_initialized) return;
    FirebaseMessaging.onMessage.listen((msg) {
      final title = msg.notification?.title ?? 'নতুন আপডেট';
      final body = msg.notification?.body ?? '';
      onMessage(title, body);
    });
  }
}
