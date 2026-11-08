import 'package:firebase_auth/firebase_auth.dart' as firebase;

import 'auth_token_store.dart';

/// Identity presented to the candidate API. The active app signs in with
/// Firebase; the backend must verify this ID token with Firebase Admin SDK.
abstract interface class ApiTokenProvider {
  Future<String?> token();

  /// Called after the API rejects an authenticated request. Firebase owns its
  /// session, so an API rejection must not silently sign the user out of it.
  Future<void> onUnauthorized();
}

class FirebaseIdTokenProvider implements ApiTokenProvider {
  const FirebaseIdTokenProvider();

  @override
  Future<String?> token() async =>
      await firebase.FirebaseAuth.instance.currentUser?.getIdToken();

  @override
  Future<void> onUnauthorized() async {}
}

/// Compatibility adapter for the dormant custom bearer-token auth service.
/// It is never selected by the active Firebase-backed application.
class StoredBearerTokenProvider implements ApiTokenProvider {
  const StoredBearerTokenProvider(this.store);

  final AuthTokenStorage store;

  @override
  Future<String?> token() => store.read();

  @override
  Future<void> onUnauthorized() => store.clear();
}
