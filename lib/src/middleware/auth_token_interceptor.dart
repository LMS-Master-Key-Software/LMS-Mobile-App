import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_token_store.dart';
import '../services/api_token_provider.dart';
import '../services/device_identity_service.dart';
import '../services/installation_secret_service.dart';
import '../services/session_expiry_service.dart';
import '../utils/logger.dart';

/// Attaches credentials only to the configured HTTPS API origin.
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor({
    AuthTokenStore? tokenStore,
    ApiTokenProvider? tokenProvider,
    DeviceIdentityService? deviceIdentity,
    InstallationSecretService? installationSecret,
    SessionExpiryService? sessionExpiry,
  })  : _tokenProvider = tokenProvider ??
            StoredBearerTokenProvider(tokenStore ?? AuthTokenStore.instance),
        _deviceIdentity = deviceIdentity ?? DeviceIdentityService.instance,
        _installationSecret =
            installationSecret ?? InstallationSecretService.instance,
        _sessionExpiry = sessionExpiry ?? SessionExpiryService.instance;

  static const String _tokenAttachedKey = 'auth.token_attached';

  final ApiTokenProvider _tokenProvider;
  final DeviceIdentityService _deviceIdentity;
  final InstallationSecretService _installationSecret;
  final SessionExpiryService _sessionExpiry;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (_isTrustedApiOrigin(options)) {
        final token = await _tokenProvider.token();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
          options.extra[_tokenAttachedKey] = true;
        }

        final installId = await _deviceIdentity.getInstallId();
        if (installId != null && installId.isNotEmpty) {
          options.headers[DeviceIdentityService.headerName] = installId;
          options.headers[DeviceIdentityService.platformHeaderName] =
              _deviceIdentity.platform;
        }

        final secret = await _installationSecret.getSecret();
        if (!InstallationSecretService.isValid(secret)) {
          throw StateError('Installation secret is invalid.');
        }
        options.headers[InstallationSecretService.headerName] = secret;
      }
      handler.next(options);
    } catch (error) {
      handler.reject(DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: error));
    }
  }

  bool _isTrustedApiOrigin(RequestOptions options) {
    final base = Uri.tryParse(options.baseUrl);
    final request = options.uri;
    if (base == null ||
        !base.hasAuthority ||
        request.scheme != base.scheme ||
        request.host.toLowerCase() != base.host.toLowerCase() ||
        request.port != base.port) {
      return false;
    }
    if (request.scheme == 'https') return true;
    return kDebugMode &&
        request.scheme == 'http' &&
        (request.host == 'localhost' || request.host == '127.0.0.1');
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final carriedToken = err.requestOptions.extra[_tokenAttachedKey] == true;
    if (carriedToken && err.response?.statusCode == 401) {
      try {
        await _tokenProvider.onUnauthorized();
      } catch (error) {
        AppLogger.warning('API token cleanup failed',
            category: LogCategory.auth,
            context: {'type': error.runtimeType.toString()});
      }
      _sessionExpiry.notifyExpired();
    }
    handler.next(err);
  }
}
