import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../config/app_config.dart';
import '../../utils/failure.dart';
import '../../utils/typedefs.dart';
import 'api_runtime.dart';

/// Uses the one shared Dio instance. Real requests fail closed when no API is
/// configured; this class never substitutes local demo content.
class BackendApiClient {
  static int _requestSequence = 0;

  BackendApiClient({Dio? dio, ApiRuntime? runtime})
      : _injectedDio = dio,
        _injectedRuntime = runtime;

  final Dio? _injectedDio;
  final ApiRuntime? _injectedRuntime;
  Dio get _dio => _injectedDio ?? AppConfig.dio;
  ApiRuntime get _runtime => _injectedRuntime ?? AppConfig.apiRuntime;

  FutureEither<T> request<T>(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    required T Function(Object?) decode,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    if (!_runtime.isConfigured) {
      return left(const BackendUnavailableFailure(
          'Candidate API is not configured for real requests.'));
    }
    try {
      final response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {'X-Request-Id': _newRequestId()},
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return right(decode(response.data));
    } catch (error, stack) {
      return left(Failure.fromException(error, stack));
    }
  }

  FutureEither<T> upload<T>(
    String path, {
    String method = 'POST',
    required Uint8List bytes,
    required String filename,
    required T Function(Object?) decode,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    if (!_runtime.isConfigured) {
      return left(const BackendUnavailableFailure(
          'Candidate API is not configured for document upload.'));
    }
    if (bytes.isEmpty || filename.trim().isEmpty) {
      return left(const ValidationFailure('Select a document to upload.'));
    }
    final data = FormData.fromMap({
      'document': MultipartFile.fromBytes(bytes, filename: filename),
    });
    try {
      final response = await _dio.request<Object?>(
        path,
        data: data,
        options: Options(
          method: method,
          contentType: Headers.multipartFormDataContentType,
          headers: {'X-Request-Id': _newRequestId()},
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return right(decode(response.data));
    } catch (error, stack) {
      return left(Failure.fromException(error, stack));
    }
  }

  static String _newRequestId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_requestSequence++}';
}
