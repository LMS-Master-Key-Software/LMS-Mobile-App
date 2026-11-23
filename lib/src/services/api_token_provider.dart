import 'auth_token_store.dart';

/// Identity presented to the candidate API: the Laravel bearer token issued
/// by `POST /v1/auth/login`.
abstract interface class ApiTokenProvider {
  Future<String?> token();

  /// Called after the API rejects an authenticated request, so a rejected
  /// token is not presented again.
  Future<void> onUnauthorized();
}

/// The only provider the app uses: the stored Laravel bearer token.
class StoredBearerTokenProvider implements ApiTokenProvider {
  const StoredBearerTokenProvider(this.store);

  final AuthTokenStorage store;

  @override
  Future<String?> token() => store.read();

  @override
  Future<void> onUnauthorized() => store.clear();
}
