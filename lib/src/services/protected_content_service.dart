import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/logger.dart';

/// Best-effort native screen protection; server authorization remains required.
abstract final class ProtectedContentService {
  static const _methods = MethodChannel('com.masterkeyacademy/protected');
  static const _captureEvents =
      EventChannel('com.masterkeyacademy/capture-events');

  static int _activeLeases = 0;
  static Future<void> _channelQueue = Future<void>.value();

  static bool get supportsCaptureMonitoring => !kIsWeb && Platform.isIOS;

  static Stream<bool> get captureState => _captureEvents
      .receiveBroadcastStream()
      .map((event) => event == true)
      .distinct();

  static Future<void> acquire() async {
    _activeLeases++;
    if (_activeLeases == 1) await _setAndroidSecure(true);
  }

  static Future<void> release() async {
    if (_activeLeases == 0) return;
    _activeLeases--;
    if (_activeLeases == 0) await _setAndroidSecure(false);
  }

  static Future<void> _setAndroidSecure(bool enabled) async {
    if (kIsWeb || !Platform.isAndroid) return;
    _channelQueue = _channelQueue.then((_) async {
      try {
        await _methods.invokeMethod<void>('setSecureWindow', enabled);
      } on PlatformException catch (error, stackTrace) {
        AppLogger.warning(
          'Android protected-window setting failed',
          error: error,
          stackTrace: stackTrace,
          category: LogCategory.app,
        );
      } on MissingPluginException catch (error, stackTrace) {
        AppLogger.warning(
          'Android protected-window channel is unavailable',
          error: error,
          stackTrace: stackTrace,
          category: LogCategory.app,
        );
      }
    });
    await _channelQueue;
  }
}
