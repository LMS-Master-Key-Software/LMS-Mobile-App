import 'dart:async';

/// Broadcasts a local server-authorization failure (HTTP 401) so session state
/// can be cleared once, outside any individual screen.
///
/// This is intentionally not a network service: the interceptor clears the
/// stored token before notifying listeners.
class SessionExpiryService {
  SessionExpiryService._();

  static final SessionExpiryService instance = SessionExpiryService._();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get expired => _controller.stream;

  void notifyExpired() {
    if (!_controller.isClosed) _controller.add(null);
  }

  Future<void> dispose() => _controller.close();
}
