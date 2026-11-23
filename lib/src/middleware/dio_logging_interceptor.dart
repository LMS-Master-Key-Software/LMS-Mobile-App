import 'package:dio/dio.dart';
import '../utils/logger.dart';

/// Dio middleware: structured request/response/error logs via [AppLogger.network].
class DioLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['loggingStartedAt'] = DateTime.now();
    AppLogger.network(
      'HTTP request started',
      // The full URI, not just the path: a 404 is usually the wrong host or a
      // missing `/api` prefix, and the path alone hides both. Query strings
      // are redacted by AppLogger. Request bodies are never logged — the
      // login body carries the password.
      context: {'method': options.method, 'url': options.uri},
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final startedAt = response.requestOptions.extra['loggingStartedAt'];
    final durationMs = startedAt is DateTime
        ? DateTime.now().difference(startedAt).inMilliseconds
        : null;
    final statusCode = response.statusCode ?? 0;
    final context = {
      'method': response.requestOptions.method,
      'url': response.requestOptions.uri,
      'statusCode': statusCode,
      if (durationMs != null) 'durationMs': durationMs,
    };
    if (statusCode >= 200 && statusCode < 300) {
      AppLogger.network('HTTP response received', context: context);
    } else {
      AppLogger.error(
        'HTTP response failed',
        category: LogCategory.network,
        // The body is the only place the server says *why* it refused.
        context: {...context, 'body': _body(response.data)},
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final startedAt = err.requestOptions.extra['loggingStartedAt'];
    final durationMs = startedAt is DateTime
        ? DateTime.now().difference(startedAt).inMilliseconds
        : null;
    AppLogger.error(
      'HTTP request failed',
      category: LogCategory.network,
      context: {
        'method': err.requestOptions.method,
        'url': err.requestOptions.uri,
        'statusCode': err.response?.statusCode,
        'type': err.type.name,
        if (durationMs != null) 'durationMs': durationMs,
        if (err.response?.data != null) 'body': _body(err.response!.data),
        // `connectionError` and `badCertificate` carry the real cause here
        // (TLS refusal, DNS failure); the type alone does not say which.
        if (err.response == null && err.message != null) 'cause': err.message,
      },
    );
    handler.next(err);
  }

  /// One readable line of a response body. Truncated so a large HTML error
  /// page cannot flood the terminal; [AppLogger] redacts secrets in it.
  static String _body(Object? data, {int limit = 600}) {
    final text = data.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return '<empty>';
    return text.length <= limit
        ? text
        : '${text.substring(0, limit)}… (${text.length} chars)';
  }
}
