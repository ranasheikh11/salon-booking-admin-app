import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only API logger with automatic masking for passwords and tokens.
class NetworkLogger {
  NetworkLogger._();

  static const _secretKeys = {'password', 'currentPassword', 'newPassword', 'token'};

  static void logRequest(RequestOptions options) {
    if (!kDebugMode) return;
    final body = _formatData(options.data);
    debugPrint('[API ->] ${options.method} ${options.uri}${body.isEmpty ? "" : " | body=$body"}');
  }

  static void logResponse(Response<dynamic> response) {
    if (!kDebugMode) return;
    final req = response.requestOptions;
    final res = _truncate('${response.data}');
    debugPrint('[API <-] ${response.statusCode} ${req.method} ${req.uri} | res=$res');
  }

  static void logError(DioException err) {
    if (!kDebugMode) return;
    final req = err.requestOptions;
    final code = err.response?.statusCode ?? 'NO_RES';
    final body = _truncate('${err.response?.data ?? err.message}');
    debugPrint('[API XX] $code ${req.method} ${req.uri} | err=$body');
  }

  static String _formatData(dynamic data) {
    if (data == null) return '';
    if (data is FormData) {
      final files = data.files.map((f) => f.value.filename ?? f.key).join(', ');
      return '<FormData files=[$files]>';
    }
    if (data is Map) {
      final masked = data.map((k, v) => MapEntry(k, _secretKeys.contains(k.toString()) ? '***' : v));
      return _truncate('$masked');
    }
    return _truncate('$data');
  }

  static String _truncate(String text, [int max = 280]) {
    return text.length <= max ? text : '${text.substring(0, max)}...';
  }
}
