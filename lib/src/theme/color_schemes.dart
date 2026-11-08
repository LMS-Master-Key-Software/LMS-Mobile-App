import 'package:flutter/material.dart';

import 'brand_colors.dart';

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
    this.gold = AppBrandColors.gold,
    this.onGold = AppBrandColors.burgundy,
    this.burgundy = AppBrandColors.burgundy,
    this.onBurgundy = AppBrandColors.white,
    this.selected = AppBrandColors.lightBurgundy,
    this.onSelected = AppBrandColors.burgundy,
    this.hover = const Color(0x14450E20),
    this.pressed = const Color(0x24450E20),
    this.disabled = const Color(0xFFF0E7D8),
    this.onDisabled = const Color(0xFF9C8B8F),
    this.divider = AppBrandColors.border,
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
  final Color gold;
  final Color onGold;
  final Color burgundy;
  final Color onBurgundy;
  final Color selected;
  final Color onSelected;
  final Color hover;
  final Color pressed;
  final Color disabled;
  final Color onDisabled;
  final Color divider;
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
    Color? gold,
    Color? onGold,
    Color? burgundy,
    Color? onBurgundy,
    Color? selected,
    Color? onSelected,
    Color? hover,
    Color? pressed,
    Color? disabled,
    Color? onDisabled,
    Color? divider,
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
      gold: gold ?? this.gold,
      onGold: onGold ?? this.onGold,
      burgundy: burgundy ?? this.burgundy,
      onBurgundy: onBurgundy ?? this.onBurgundy,
      selected: selected ?? this.selected,
      onSelected: onSelected ?? this.onSelected,
      hover: hover ?? this.hover,
      pressed: pressed ?? this.pressed,
      disabled: disabled ?? this.disabled,
      onDisabled: onDisabled ?? this.onDisabled,
      divider: divider ?? this.divider,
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
      gold: Color.lerp(gold, other.gold, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      burgundy: Color.lerp(burgundy, other.burgundy, t)!,
      onBurgundy: Color.lerp(onBurgundy, other.onBurgundy, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      onSelected: Color.lerp(onSelected, other.onSelected, t)!,
      hover: Color.lerp(hover, other.hover, t)!,
      pressed: Color.lerp(pressed, other.pressed, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      onDisabled: Color.lerp(onDisabled, other.onDisabled, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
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

/// Helper class to define the actual color palettes.
class AppPalettes {
  AppPalettes._();

  static const light = AppColorsExtension(
    success: AppBrandColors.success,
    onSuccess: Colors.white,
    successContainer: AppBrandColors.successContainer,
    onSuccessContainer: AppBrandColors.onSuccessContainer,
    warning: AppBrandColors.warning,
    onWarning: Colors.white,
    warningContainer: AppBrandColors.warningContainer,
    onWarningContainer: AppBrandColors.onWarningContainer,
    info: AppBrandColors.info,
    onInfo: Colors.white,
    infoContainer: AppBrandColors.infoContainer,
    onInfoContainer: AppBrandColors.onInfoContainer,
    focus: AppBrandColors.burgundySoft,
    skeleton: AppBrandColors.creamDeep,
    overlay: AppBrandColors.overlayLight,
    gold: AppBrandColors.gold,
    onGold: AppBrandColors.burgundy,
    burgundy: AppBrandColors.burgundy,
    onBurgundy: Colors.white,
    selected: AppBrandColors.lightBurgundy,
    onSelected: AppBrandColors.burgundy,
    hover: Color(0x14450E20),
    pressed: Color(0x24450E20),
    disabled: AppBrandColors.creamDeeper,
    onDisabled: Color(0xFF9C8B8F),
    divider: AppBrandColors.border,
  );

  static const dark = AppColorsExtension(
    success: AppBrandColors.successDark,
    onSuccess: AppBrandColors.onSuccessDark,
    successContainer: AppBrandColors.successContainerDark,
    onSuccessContainer: AppBrandColors.onSuccessContainerDark,
    warning: AppBrandColors.warningDark,
    onWarning: AppBrandColors.onWarningDark,
    warningContainer: AppBrandColors.warningContainerDark,
    onWarningContainer: AppBrandColors.onWarningContainerDark,
    info: AppBrandColors.infoDark,
    onInfo: AppBrandColors.onInfoDark,
    infoContainer: AppBrandColors.infoContainerDark,
    onInfoContainer: AppBrandColors.onInfoContainerDark,
    focus: AppBrandColors.gold,
    skeleton: AppBrandColors.darkSurfaceHigh,
    overlay: AppBrandColors.overlayDark,
    gold: AppBrandColors.gold,
    onGold: AppBrandColors.burgundyDeep,
    burgundy: AppBrandColors.gold,
    onBurgundy: AppBrandColors.burgundyDeep,
    selected: AppBrandColors.burgundySoft,
    onSelected: AppBrandColors.goldSoft,
    hover: Color(0x22F0CA68),
    pressed: Color(0x33F0CA68),
    disabled: AppBrandColors.darkSurfaceHigh,
    onDisabled: Color(0xFF8A7378),
    divider: AppBrandColors.darkOutlineVariant,
  );
}
