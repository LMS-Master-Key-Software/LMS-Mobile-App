import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../utils/logger.dart';

/// System presentation for the inline/fullscreen lecture player.
///
/// The application itself is portrait-only (see `main.dart`). While a lecture
/// player is mounted the device may also rotate to landscape so the player can
/// follow the device orientation; leaving the player restores the portrait
/// lock.
abstract final class LecturePlayerPresentation {
  static const _rotatable = <DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static const _landscape = <DeviceOrientation>[
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static const appDefault = <DeviceOrientation>[DeviceOrientation.portraitUp];

  static Future<void> _apply({
    required List<DeviceOrientation> orientations,
    required SystemUiMode uiMode,
  }) async {
    try {
      await SystemChrome.setPreferredOrientations(orientations);
      await SystemChrome.setEnabledSystemUIMode(uiMode);
    } on PlatformException catch (error, stackTrace) {
      AppLogger.warning(
        'Lecture player presentation update failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  /// Player mounted inline: rotation is allowed so landscape can trigger
  /// fullscreen, and the status bar stays visible.
  static Future<void> allowRotation() =>
      _apply(orientations: _rotatable, uiMode: SystemUiMode.edgeToEdge);

  /// Fullscreen requested from the fullscreen button: force landscape and hide
  /// the system bars.
  static Future<void> enterLockedFullscreen() =>
      _apply(orientations: _landscape, uiMode: SystemUiMode.immersiveSticky);

  /// Fullscreen entered because the device was rotated: hide the system bars
  /// but keep portrait available, otherwise rotating back could never exit.
  static Future<void> enterRotatedFullscreen() =>
      _apply(orientations: _rotatable, uiMode: SystemUiMode.immersiveSticky);

  /// Leaves a fullscreen that was entered from the fullscreen button.
  ///
  /// Simply widening the allowed orientations back out does **not** bring the
  /// player back to portrait. The platform only re-evaluates the interface
  /// orientation when the current one stops being allowed, and landscape is
  /// still in [_rotatable] — so the app stays landscape while the device is
  /// held upright. Worse, the view keeps reporting landscape, and the
  /// player package's auto-fullscreen sees `isLandscape && !enabled` on the
  /// next frame and puts the player straight back into fullscreen. That is
  /// why pressing the button a second time appeared to do nothing.
  ///
  /// Pinning portrait forces the rotation to happen, then rotation is
  /// re-enabled so turning the device can still open fullscreen again.
  static Future<void> exitLockedFullscreen() async {
    await _apply(orientations: appDefault, uiMode: SystemUiMode.edgeToEdge);
    await _awaitPortrait();
    await _apply(orientations: _rotatable, uiMode: SystemUiMode.edgeToEdge);
  }

  /// Waits for the platform to report a portrait view.
  ///
  /// Polling the real view avoids guessing a fixed animation duration: the
  /// rotation is driven by the OS and its timing differs per device. The
  /// timeout keeps a device that refuses to rotate from hanging the exit.
  static Future<void> _awaitPortrait({
    Duration timeout = const Duration(seconds: 1),
    Duration interval = const Duration(milliseconds: 50),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (isLandscape && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(interval);
    }
  }

  /// Whether the platform view is currently wider than it is tall.
  @visibleForTesting
  static bool get isLandscape {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return false;
    final view = views.first;
    final size = view.physicalSize / view.devicePixelRatio;
    return size.width > size.height;
  }

  /// Player closed: restore the application-wide portrait lock.
  static Future<void> restoreAppDefault() =>
      _apply(orientations: appDefault, uiMode: SystemUiMode.edgeToEdge);
}
