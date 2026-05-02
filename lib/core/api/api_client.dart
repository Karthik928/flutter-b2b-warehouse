import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio;
  String? _currentToken;

  ApiClient._(this._dio);

  factory ApiClient(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        // Increased timeouts to handle cold-start delays
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
      ),
    );
    dio.interceptors.add(LogInterceptor(responseBody: true, requestBody: true));

    return ApiClient._(dio);
  }

  void setAuthToken(String? token) {
    _currentToken = token;
    if (token == null) {
      _dio.options.headers.remove('Authorization');
      _dio.options.queryParameters.remove('token');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  String? get currentToken => _currentToken;

  Dio get dio => _dio;
}
