import 'package:dio/dio.dart';
import '../utils/json_parser.dart';
import 'network_response.dart';

class NetworkErrorMapper {
  NetworkErrorMapper._();

  static NetworkResponse<T> fromDio<T>(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return NetworkResponse.fail(
        statusCode: 408,
        message: 'সার্ভার থেকে সাড়া পেতে দেরি হচ্ছে। ইন্টারনেট চেক করুন।',
      );
    }

    if (e.response == null) {
      return NetworkResponse.fail(
        message: 'সার্ভারের সাথে সংযোগ পাওয়া যাচ্ছে না। ইন্টারনেট ও সার্ভার চেক করুন।',
      );
    }

    final body = JsonParser.asMap(e.response?.data);
    final errors = <String, String>{};
    for (final item in JsonParser.asList(body['errors'])) {
      final m = JsonParser.asMap(item);
      final field = JsonParser.asString(m['field']);
      final msg = JsonParser.asString(m['message']);
      if (field.isNotEmpty && msg.isNotEmpty) errors[field] = msg;
    }

    return NetworkResponse.fail(
      statusCode: e.response?.statusCode ?? 500,
      message: JsonParser.asString(body['message'], 'সার্ভার ত্রুটি হয়েছে'),
      fieldErrors: errors,
    );
  }
}
