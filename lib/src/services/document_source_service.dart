import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:fpdart/fpdart.dart';

import '../config/app_config.dart';
import '../utils/failure.dart';
import '../utils/typedefs.dart';

/// Fetches the bytes behind a short-lived signed document URL.
///
/// The API contract hands out an HTTPS URL (`.../view-url`), so the real path
/// is a plain authenticated download through the shared Dio instance — the
/// interceptor attaches the bearer token and installation headers.
///
/// Mock fixtures point at the reserved host [mockHost]; those resolve to a
/// bundled asset so the viewer renders real content with no network, while the
/// DTO still carries the HTTPS URL the contract specifies.
class DocumentSourceService {
  DocumentSourceService._();

  static final DocumentSourceService instance = DocumentSourceService._();

  /// Reserved host used only by `assets/mock_api/*` fixtures.
  static const mockHost = 'mock.local';
  static const mockAsset = 'assets/mock_api/sample_attachment.pdf';

  FutureEither<Uint8List> bytes(Uri url, {Dio? dio}) async {
    if (url.host == mockHost) {
      try {
        final data = await rootBundle.load(mockAsset);
        return right(data.buffer.asUint8List());
      } catch (error, stackTrace) {
        return left(Failure.fromException(
          const ServerFailure('The mock document could not be read.'),
          stackTrace,
        ));
      }
    }
    try {
      final response = await (dio ?? AppConfig.dio).getUri<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final payload = response.data;
      if (payload == null || payload.isEmpty) {
        return left(const ServerFailure('The document was empty.'));
      }
      return right(Uint8List.fromList(payload));
    } catch (error, stackTrace) {
      return left(Failure.fromException(error, stackTrace));
    }
  }
}
