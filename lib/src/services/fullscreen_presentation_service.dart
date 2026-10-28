import 'package:flutter/services.dart';

import '../utils/logger.dart';

/// Reference-counts fullscreen system presentation across route replacements.
abstract final class FullscreenPresentationService {
  static int _leases = 0;
  static Future<void> _queue = Future<void>.value();

  static Future<void> acquire() async {
    _leases++;
    if (_leases == 1) {
      await _enqueue(() async {
        await SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      });
    }
  }

  static Future<void> release() async {
    if (_leases == 0) return;
    _leases--;
    if (_leases == 0) {
      await _enqueue(() async {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        await SystemChrome.setPreferredOrientations(const []);
      });
    }
  }

  static Future<void> _enqueue(Future<void> Function() action) {
    _queue = _queue.then((_) async {
      try {
        await action();
      } on PlatformException catch (error, stackTrace) {
        AppLogger.warning(
          'Fullscreen system presentation update failed',
          error: error,
          stackTrace: stackTrace,
          category: LogCategory.app,
        );
      }
    });
    return _queue;
  }
}
