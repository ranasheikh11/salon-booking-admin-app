import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_endpoints.dart';
import '../utils/json_parser.dart';
import 'network_error_mapper.dart';
import 'network_logger.dart';
import 'network_response.dart';
import 'token_storage.dart';

class NetworkCaller {
  final Dio _dio;
  final TokenStorage _tokenStorage;
  VoidCallback? onUnauthorized;

  NetworkCaller({
    Dio? dio,
    TokenStorage? tokenStorage,
    this.onUnauthorized,
  })  : _tokenStorage = tokenStorage ?? TokenStorage(),
        _dio = dio ?? _createDio() {
    _dio.interceptors.add(_buildInterceptor());
  }

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  InterceptorsWrapper _buildInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _tokenStorage.getToken();
        if (token != null && !options.headers.containsKey('Authorization')) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        NetworkLogger.logRequest(options);
        handler.next(options);
      },
      onResponse: (response, handler) {
        NetworkLogger.logResponse(response);
        handler.next(response);
      },
      onError: (err, handler) {
        NetworkLogger.logError(err);
        if (err.response?.statusCode == 401) {
          onUnauthorized?.call();
        }
        handler.next(err);
      },
    );
  }

  Future<NetworkResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic data)? parser,
  }) =>
      _request(() => _dio.get(path, queryParameters: query), parser);

  Future<NetworkResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? query,
    T Function(dynamic data)? parser,
  }) =>
      _request(() => _dio.post(path, data: data, queryParameters: query), parser);

  Future<NetworkResponse<T>> patch<T>(String path, {dynamic data, T Function(dynamic data)? parser}) =>
      _request(() => _dio.patch(path, data: data), parser);

  Future<NetworkResponse<T>> delete<T>(String path, {dynamic data, T Function(dynamic data)? parser}) =>
      _request(() => _dio.delete(path, data: data), parser);

  Future<NetworkResponse<T>> uploadImageBytes<T>(
    Uint8List bytes,
    String fileName, {
    String folder = 'general',
    T Function(dynamic data)? parser,
  }) {
    final ext = fileName.split('.').last.toLowerCase();
    final sub = ext == 'webp' ? 'webp' : (ext == 'png' ? 'png' : 'jpeg');
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(bytes, filename: fileName, contentType: DioMediaType('image', sub)),
    });
    return _request(() => _dio.post(ApiEndpoints.uploadImage, queryParameters: {'folder': folder}, data: formData), parser);
  }

  Future<NetworkResponse<T>> _request<T>(
    Future<Response<dynamic>> Function() call,
    T Function(dynamic data)? parser,
  ) async {
    try {
      final res = await call();
      final body = JsonParser.asMap(res.data);
      final rawData = body.containsKey('data') ? body['data'] : res.data;
      final parsed = parser != null ? parser(rawData) : rawData as T?;
      return NetworkResponse.ok(
        statusCode: res.statusCode ?? 200,
        message: JsonParser.asString(body['message'], 'সফল হয়েছে'),
        data: parsed,
      );
    } on DioException catch (e) {
      return NetworkErrorMapper.fromDio<T>(e);
    } catch (e) {
      return NetworkResponse.fail(message: 'অপ্রত্যাশিত সমস্যা হয়েছে: $e');
    }
  }
}
