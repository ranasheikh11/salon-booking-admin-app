class NetworkResponse<T> {
  final bool success;
  final int statusCode;
  final String message;
  final T? data;
  final Map<String, String> fieldErrors;

  const NetworkResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.fieldErrors = const {},
  });

  factory NetworkResponse.ok({
    int statusCode = 200,
    String message = 'সফল হয়েছে',
    T? data,
  }) {
    return NetworkResponse<T>(
      success: true,
      statusCode: statusCode,
      message: message,
      data: data,
    );
  }

  factory NetworkResponse.fail({
    int statusCode = 0,
    required String message,
    Map<String, String> fieldErrors = const {},
  }) {
    return NetworkResponse<T>(
      success: false,
      statusCode: statusCode,
      message: message,
      fieldErrors: fieldErrors,
    );
  }
}
