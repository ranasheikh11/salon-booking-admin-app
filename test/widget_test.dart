import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_admin/app.dart';
import 'package:salon_admin/core/network/network_caller.dart';
import 'package:salon_admin/core/network/token_storage.dart';
import 'package:salon_admin/core/services/fcm_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'network_and_models_test.dart';

class NoopFcmService extends FcmService {
  @override
  Future<bool> init() async => false;
  @override
  Future<String?> getToken() async => null;
  @override
  void listenForeground(void Function(String title, String body) onMessage) {}
}

NetworkCaller _mockCaller() {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/v1'));
  dio.httpClientAdapter = FakeAdapter((req) async {
    if (req.path == '/auth/me') {
      return jsonRes({'success': true, 'data': {'id': '1', 'name': 'অ্যাডমিন', 'email': 'admin@salon.com'}});
    }
    if (req.path == '/salon') {
      return jsonRes({
        'success': true,
        'data': {
          'name': 'ঢাকা গ্রুমিং স্টুডিও ধানমন্ডি শাখা অনেক বড় নাম টেস্ট',
          'tagline': 'পরিচ্ছন্ন সেবা',
          'phone': '01711223344',
          'address': 'বাড়ি ১৪, রোড ৬, ধানমন্ডি, ঢাকা',
          'status': 'open',
          'facilities': ['এসি', 'ফ্রি ওয়াই-ফাই'],
          'footer': {'aboutText': 'আধুনিক গ্রুমিং স্টুডিও', 'copyrightText': '© ২০২৬'},
        },
      });
    }
    if (req.path == '/serials') {
      return jsonRes({
        'success': true,
        'data': [
          {
            '_id': 'ser1',
            'serialNumber': 1,
            'customerName': 'মাহমুদুল হাসান চৌধুরী অনেক লম্বা নাম টেস্ট',
            'customerPhone': '01715001122',
            'guestCount': 2,
            'services': [{'serviceId': 'sv1', 'name': 'হেয়ার কাট + দাড়ি কম্বো', 'price': 230, 'durationMinutes': 35}],
            'totalAmount': 460,
            'status': 'waiting',
            'source': 'online',
          }
        ],
      });
    }
    if (req.path == '/serials/summary') {
      return jsonRes({'success': true, 'data': {'totalSerials': 1, 'waitingCount': 1, 'totalRevenue': 230, 'revenueByMethod': {'cash': 230}}});
    }
    if (req.path == '/barbers') {
      return jsonRes({'success': true, 'data': [{'_id': 'b1', 'name': 'কামরুল হাসান', 'specialty': 'স্কিন ফেড ও ক্লাসিক হেয়ার কাট', 'experienceYears': 6, 'dutyStatus': 'available'}]});
    }
    if (req.path == '/seats') {
      return jsonRes({'success': true, 'data': [{'_id': 's1', 'seatNumber': 1, 'label': 'সিট ১', 'status': 'available'}]});
    }
    if (req.path == '/services') {
      return jsonRes({'success': true, 'data': [{'_id': 'sv1', 'name': 'ক্লাসিক হেয়ার কাট', 'category': 'চুল', 'price': 150, 'durationMinutes': 25, 'isActive': true}]});
    }
    if (req.path == '/reviews/admin') {
      return jsonRes({'success': true, 'data': [{'_id': 'r1', 'customerName': 'আরিফুল ইসলাম', 'rating': 5, 'comment': 'দারুণ সার্ভিস', 'isVisible': true}]});
    }
    return jsonRes({'success': true, 'data': {}});
  });
  return NetworkCaller(dio: dio, tokenStorage: TokenStorage());
}

void main() {
  testWidgets('Login page renders Bangla UI and validates cleanly on 360x640', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(SalonAdminApp(networkCaller: _mockCaller(), fcmService: NoopFcmService(), useGoogleFonts: false));
    await tester.pumpAndSettle();

    expect(find.text('সেলুন অ্যাডমিন লগইন'), findsOneWidget);
    await tester.tap(find.text('লগইন করুন'));
    await tester.pump();
    expect(find.text('ইমেইল লিখুন'), findsOneWidget);
    expect(find.text('পাসওয়ার্ড দিন'), findsOneWidget);
  });

  testWidgets('Admin shell tabs, sheets and forms render without overflow on 360x640', (tester) async {
    SharedPreferences.setMockInitialValues({
      'salon_admin_jwt': 'mock_token',
      'salon_admin_profile': jsonEncode({'id': '1', 'name': 'অ্যাডমিন', 'email': 'admin@salon.com'}),
    });
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(SalonAdminApp(networkCaller: _mockCaller(), fcmService: NoopFcmService(), useGoogleFonts: false));
    await tester.pumpAndSettle();

    expect(find.text('সেলুন অ্যাডমিন ড্যাশবোর্ড'), findsOneWidget);
    expect(find.byTooltip('ওয়েবসাইট প্রিভিউ'), findsOneWidget);
    expect(find.text('আজকের আয়'), findsOneWidget);

    await tester.tap(find.text('সিরিয়াল'));
    await tester.pumpAndSettle();
    expect(find.text('#1'), findsOneWidget);
    expect(find.textContaining('2 জন'), findsOneWidget);

    await tester.tap(find.text('সিটে বসান'));
    await tester.pumpAndSettle();
    expect(find.text('সিরিয়াল #1 সিটে বসান'), findsOneWidget);
    Navigator.of(tester.element(find.text('নিশ্চিত করুন'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'সম্পন্ন'));
    await tester.pumpAndSettle();
    expect(find.text('সিরিয়াল #1 সম্পন্ন ও পেমেন্ট'), findsOneWidget);
    Navigator.of(tester.element(find.text('কাজ সম্পন্ন হিসেবে সেভ করুন'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ ওয়াক-ইন'));
    await tester.pumpAndSettle();
    expect(find.text('ওয়াক-ইন সিরিয়াল যোগ করুন'), findsOneWidget);
    expect(find.text('কতজন সার্ভিস নেবেন'), findsOneWidget);
    Navigator.of(tester.element(find.text('সিরিয়াল যোগ করুন'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('সিট ও টিম'));
    await tester.pumpAndSettle();
    expect(find.text('সিট ম্যানেজমেন্ট'), findsOneWidget);

    await tester.tap(find.text('+ সিট যোগ'));
    await tester.pumpAndSettle();
    expect(find.text('নতুন সিট যোগ করুন'), findsOneWidget);
    Navigator.of(tester.element(find.text('সিট সেভ করুন'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('স্টাইলিস্ট'));
    await tester.pumpAndSettle();
    expect(find.text('কামরুল হাসান'), findsOneWidget);

    await tester.tap(find.text('+ স্টাইলিস্ট যোগ'));
    await tester.pumpAndSettle();
    expect(find.text('নতুন স্টাইলিস্ট যোগ'), findsOneWidget);
    Navigator.of(tester.element(find.text('সেভ করুন'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('সার্ভিস'));
    await tester.pumpAndSettle();
    expect(find.text('ক্লাসিক হেয়ার কাট'), findsOneWidget);

    await tester.tap(find.text('+ সার্ভিস যোগ'));
    await tester.pumpAndSettle();
    expect(find.text('নতুন সার্ভিস যোগ'), findsOneWidget);
    Navigator.of(tester.element(find.text('সেভ করুন'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('সেটিংস'));
    await tester.pumpAndSettle();
    expect(find.text('কভার ছবি ও স্টাইল-গ্যালারি'), findsOneWidget);
    expect(find.text('সেলুনের মূল তথ্য ও ম্যাপ'), findsOneWidget);

    await tester.tap(find.text('সাপ্তাহিক সময়সূচি'));
    await tester.pumpAndSettle();
    expect(find.text('সাপ্তাহিক সময়সূচি (খোলা/বন্ধ)'), findsOneWidget);
    await tester.tap(find.text('09:30 AM').first);
    await tester.pumpAndSettle();
    expect(find.text('শনিবার — খোলার সময়'), findsOneWidget);
    await tester.tap(find.text('বাতিল'));
    await tester.pumpAndSettle();
  });
}
