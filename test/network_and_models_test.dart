import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_admin/core/network/network_caller.dart';
import 'package:salon_admin/core/network/token_storage.dart';
import 'package:salon_admin/core/utils/formatters.dart';
import 'package:salon_admin/core/utils/json_parser.dart';
import 'package:salon_admin/core/utils/validators.dart';
import 'package:salon_admin/features/auth/data/admin_model.dart';
import 'package:salon_admin/features/auth/data/auth_repository.dart';
import 'package:salon_admin/features/barbers/data/barber_model.dart';
import 'package:salon_admin/features/barbers/data/barber_repository.dart';
import 'package:salon_admin/features/reviews/data/review_model.dart';
import 'package:salon_admin/features/reviews/data/review_repository.dart';
import 'package:salon_admin/features/salon_settings/data/salon_settings_model.dart';
import 'package:salon_admin/features/salon_settings/data/salon_settings_repository.dart';
import 'package:salon_admin/features/seats/data/seat_model.dart';
import 'package:salon_admin/features/seats/data/seat_repository.dart';
import 'package:salon_admin/features/serials/data/daily_summary_model.dart';
import 'package:salon_admin/features/serials/data/serial_model.dart';
import 'package:salon_admin/features/serials/data/serial_repository.dart';
import 'package:salon_admin/features/services/data/service_model.dart';
import 'package:salon_admin/features/services/data/service_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonRes(Map<String, dynamic> body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {Headers.contentTypeHeader: ['application/json']},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Null-safe models parse empty and partial JSON without crashing', () {
    expect(JsonParser.asInt('42'), 42);
    expect(JsonParser.asDouble(null, 5), 5.0);
    expect(AdminModel.fromJson(const {}).name, isNotEmpty);
    expect(SerialModel.fromJson(const {}).serialNumber, 0);
    expect(SerialModel.fromJson(const {}).guestCount, 1);
    expect(DailySummaryModel.fromJson(const {}).totalRevenue, 0);
    expect(BarberModel.fromJson(const {}).dutyStatus, 'available');
    expect(SeatModel.fromJson(const {}).label, 'সিট 1');
    expect(ServiceModel.fromJson(const {}).durationMinutes, 20);
    expect(SalonSettingsModel.fromJson(const {}).status, 'open');
    expect(SalonSettingsModel.fromJson(const {}).styleShowcase.title, isNotEmpty);
    expect(ReviewModel.fromJson(const {}).rating, 5);
  });

  test('Validators catch invalid BD phone, email and negative numbers', () {
    expect(AppValidators.email('bad'), isNotNull);
    expect(AppValidators.email('admin@salon.com'), isNull);
    expect(AppValidators.bdPhone('02712345678'), isNotNull);
    expect(AppValidators.bdPhone('01712345678'), isNull);
    expect(AppValidators.bdPhone('', optional: true), isNull);
    expect(AppValidators.positiveNumber('-5', 'দাম'), isNotNull);
    expect(AppFormatters.parseOpenDayIndices('প্রতিদিন 09:30 AM – 10:00 PM'), {0, 1, 2, 3, 4, 5, 6});
    expect(AppFormatters.parseOpenDayIndices('শনি–বুধ 09:30 AM – 10:00 PM'), {0, 1, 2, 3, 4});
    expect(AppFormatters.parseOpenDayIndices('শনি, শুক্র 10:00 AM – 09:00 PM'), {0, 6});
  });

  test('NetworkCaller and all Repositories handle API responses, 400 errors and 401 expiry', () async {
    var unauthorizedCalled = false;
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/v1'));
    dio.httpClientAdapter = FakeAdapter((req) async {
      if (req.path == '/auth/login') {
        return jsonRes({'success': true, 'data': {'token': 'jwt_123', 'admin': {'id': '1', 'name': 'Owner', 'email': 'admin@salon.com'}}});
      }
      if (req.path == '/serials' && req.method == 'GET') {
        return jsonRes({'success': true, 'data': [{'_id': 's1', 'serialNumber': 1, 'customerName': 'রহিম', 'totalAmount': 150}]});
      }
      if (req.path == '/serials/summary') {
        return jsonRes({'success': true, 'data': {'totalRevenue': 500, 'revenueByMethod': {'cash': 300, 'bkash': 200}}});
      }
      if (req.path == '/serials/walk-in') {
        return jsonRes({'success': false, 'message': 'Validation failed', 'errors': [{'field': 'customerName', 'message': 'নাম দিন'}]}, status: 400);
      }
      if (req.path == '/barbers') {
        return jsonRes({'success': true, 'data': [{'_id': 'b1', 'name': 'কামরুল হাসান'}]});
      }
      if (req.path == '/seats') {
        return jsonRes({'success': true, 'data': [{'_id': 'st1', 'seatNumber': 1, 'label': 'সিট ১'}]});
      }
      if (req.path == '/services') {
        return jsonRes({'success': true, 'data': [{'_id': 'sv1', 'name': 'হেয়ার কাট', 'price': 150}]});
      }
      if (req.path == '/salon') {
        return jsonRes({'success': true, 'data': {'name': 'ঢাকা গ্রুমিং স্টুডিও', 'status': 'open'}});
      }
      if (req.path == '/reviews/admin') {
        return jsonRes({'success': true, 'data': [{'_id': 'r1', 'customerName': 'আরিফ', 'rating': 5, 'comment': 'দারুণ'}],});
      }
      if (req.path == '/auth/me') {
        return jsonRes({'success': false, 'message': 'Token expired'}, status: 401);
      }
      return jsonRes({'success': true, 'data': {}});
    });

    final caller = NetworkCaller(dio: dio, tokenStorage: TokenStorage(), onUnauthorized: () => unauthorizedCalled = true);
    final authRepo = AuthRepository(caller: caller);
    final loginRes = await authRepo.login(email: 'admin@salon.com', password: 'secret');
    expect(loginRes.success, isTrue);

    expect((await SerialRepository(caller).listSerials()).data?.length, 1);
    expect((await SerialRepository(caller).getSummary()).data?.bkashRevenue, 200);
    final walkInFail = await SerialRepository(caller).addWalkIn(customerName: '', serviceIds: const []);
    expect(walkInFail.success, isFalse);
    expect(walkInFail.fieldErrors['customerName'], 'নাম দিন');

    expect((await BarberRepository(caller).listBarbers()).data?.first.name, 'কামরুল হাসান');
    expect((await SeatRepository(caller).listSeats()).data?.first.label, 'সিট ১');
    expect((await ServiceRepository(caller).listServices()).data?.first.price, 150);
    expect((await SalonSettingsRepository(caller).getSalon()).data?.name, 'ঢাকা গ্রুমিং স্টুডিও');
    expect((await ReviewRepository(caller).listAdminReviews()).data?.first.rating, 5);

    await caller.get<dynamic>('/auth/me');
    expect(unauthorizedCalled, isTrue);
  });
}
