import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/utils/json_parser.dart';
import 'admin_model.dart';

class AuthRepository {
  final NetworkCaller caller;
  final TokenStorage storage;

  AuthRepository({required this.caller, TokenStorage? storage})
      : storage = storage ?? TokenStorage();

  Future<NetworkResponse<AdminModel>> login({
    required String email,
    required String password,
  }) async {
    final res = await caller.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {'email': email.trim(), 'password': password},
      parser: JsonParser.asMap,
    );

    if (!res.success || res.data == null) {
      return NetworkResponse.fail(
        statusCode: res.statusCode,
        message: res.message,
        fieldErrors: res.fieldErrors,
      );
    }

    final token = JsonParser.asString(res.data!['token']);
    final adminMap = JsonParser.asMap(res.data!['admin']);
    if (token.isEmpty) {
      return NetworkResponse.fail(message: 'সার্ভার থেকে লগইন টোকেন পাওয়া যায়নি');
    }

    await storage.saveSession(token, adminMap);
    return NetworkResponse.ok(data: AdminModel.fromJson(adminMap), message: res.message);
  }

  Future<AdminModel?> restoreSession() async {
    final token = await storage.getToken();
    if (token == null) return null;
    final res = await caller.get<AdminModel>(
      ApiEndpoints.me,
      parser: (d) => AdminModel.fromJson(JsonParser.asMap(d)),
    );
    if (res.success && res.data != null) return res.data;
    final cached = await storage.getAdmin();
    return cached != null ? AdminModel.fromJson(cached) : null;
  }

  Future<void> registerFcmToken(String fcmToken) async {
    await caller.post<void>(ApiEndpoints.fcmToken, data: {'token': fcmToken});
  }

  Future<void> removeFcmToken(String fcmToken) async {
    await caller.delete<void>(ApiEndpoints.fcmToken, data: {'token': fcmToken});
  }

  Future<NetworkResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return caller.patch<void>(
      ApiEndpoints.changePassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  Future<void> logout() => storage.clear();
}
