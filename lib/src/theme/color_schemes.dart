import 'package:flutter/material.dart';

/// App-specific colors that aren't part of the standard [ColorScheme].
/// Access via `context.appColors` (defined in `context_extension.dart`).
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.info,
    required this.onInfo,
    required this.focus,
    required this.skeleton,
    required this.overlay,
    this.successContainer,
    this.onSuccessContainer,
    this.warningContainer,
    this.onWarningContainer,
    this.infoContainer,
    this.onInfoContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color info;
  final Color onInfo;
  final Color focus;
  final Color skeleton;
  final Color overlay;
  final Color? successContainer;
  final Color? onSuccessContainer;
  final Color? warningContainer;
  final Color? onWarningContainer;
  final Color? infoContainer;
  final Color? onInfoContainer;

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? info,
    Color? onInfo,
    Color? focus,
    Color? skeleton,
    Color? overlay,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      focus: focus ?? this.focus,
      skeleton: skeleton ?? this.skeleton,
      overlay: overlay ?? this.overlay,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t),
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t),
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t),
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t),
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t),
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t),
    );
  }
}

/// Helper class to define the actual color palettes
class AppPalettes {
  AppPalettes._();

  static const light = AppColorsExtension(
    success: Color(0xFF168568),
    onSuccess: Colors.white,
    successContainer: Color(0xFFDDF3EB),
    onSuccessContainer: Color(0xFF075B46),
    warning: Color(0xFF8A5A00),
    onWarning: Colors.white,
    warningContainer: Color(0xFFFFF1D4),
    onWarningContainer: Color(0xFF684300),
    info: Color(0xFF1268A7),
    onInfo: Colors.white,
    infoContainer: Color(0xFFE1F1FA),
    onInfoContainer: Color(0xFF103C5A),
    focus: Color(0xFF087F8C),
    skeleton: Color(0xFFE8EEF2),
    overlay: Color(0x990B2238),
  );

  static const dark = AppColorsExtension(
    success: Color(0xFF81D7BA),
    onSuccess: Color(0xFF003A2C),
    successContainer: Color(0xFF075B46),
    onSuccessContainer: Color(0xFFC5F0E2),
    warning: Color(0xFFFFC56E),
    onWarning: Color(0xFF402900),
    warningContainer: Color(0xFF684300),
    onWarningContainer: Color(0xFFFFE3AE),
    info: Color(0xFF8BC8EF),
    onInfo: Color(0xFF0D3550),
    infoContainer: Color(0xFF174E72),
    onInfoContainer: Color(0xFFD0EAFA),
    focus: Color(0xFF70D0D3),
    skeleton: Color(0xFF33434E),
    overlay: Color(0xCC000000),
  );
}

/// Access semantic colors via `context.appColors` from `context_extension.dart`.
/// Example: `context.appColors.success`
