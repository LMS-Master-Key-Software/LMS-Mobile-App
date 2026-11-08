import 'package:flutter/services.dart';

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

  /// Player closed: restore the application-wide portrait lock.
  static Future<void> restoreAppDefault() =>
      _apply(orientations: appDefault, uiMode: SystemUiMode.edgeToEdge);
}
