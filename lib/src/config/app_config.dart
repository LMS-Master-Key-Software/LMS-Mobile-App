import '../middleware/auth_token_interceptor.dart';
import '../middleware/dio_logging_interceptor.dart';
import 'package:dio/dio.dart';
import '../middleware/logging_http_client.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../services/api/api_runtime.dart';

class AppConfig {
  AppConfig._();
  static late final Dio dio;
  static late final http.Client httpClient;

  static String get baseUrl => _getBaseUrl();
  static ApiRuntime get apiRuntime => ApiRuntime.fromEnvironment();

  static Future<void> init() async {
    dio = Dio(
      BaseOptions(
        baseUrl: _getBaseUrl(),
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(DioLoggingInterceptor());
    dio.interceptors.add(AuthTokenInterceptor());

    httpClient = LoggingHttpClient(http.Client());
  }

  static String _getBaseUrl() {
    return dotenv.get('API_BASE_URL', fallback: ApiDefaults.baseUrl);
  }
}
