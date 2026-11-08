import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'brand_colors.dart';
import 'text_theme.dart';
import 'color_schemes.dart';

Color _colorFromHex(String hex) {
  final cleaned = hex.replaceFirst('#', '');
  return Color(int.parse('ff$cleaned', radix: 16));
}

/// Custom theme extension for spacing and other design tokens.
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({
    required this.paddingSmall,
    required this.paddingMedium,
    required this.paddingLarge,
    required this.borderRadiusSmall,
    required this.borderRadiusMedium,
    required this.borderRadiusLarge,
    required this.cardElevation,
    this.iconSmall = 18,
    this.iconMedium = 22,
    this.iconLarge = 28,
    this.controlHeight = 52,
    this.cardRadius = 20,
    this.buttonRadius = 14,
  });

  final double paddingSmall;
  final double paddingMedium;
  final double paddingLarge;
  final double borderRadiusSmall;
  final double borderRadiusMedium;
  final double borderRadiusLarge;
  final double cardElevation;
  final double iconSmall;
  final double iconMedium;
  final double iconLarge;
  final double controlHeight;
  final double cardRadius;
  final double buttonRadius;

  static const fallback = AppDesignTokens(
    paddingSmall: 8,
    paddingMedium: 16,
    paddingLarge: 24,
    borderRadiusSmall: 8,
    borderRadiusMedium: 14,
    borderRadiusLarge: 20,
    cardElevation: 0,
    iconSmall: 18,
    iconMedium: 22,
    iconLarge: 28,
    controlHeight: 52,
    cardRadius: 20,
    buttonRadius: 14,
  );

  @override
  ThemeExtension<AppDesignTokens> copyWith({
    double? paddingSmall,
    double? paddingMedium,
    double? paddingLarge,
    double? borderRadiusSmall,
    double? borderRadiusMedium,
    double? borderRadiusLarge,
    double? cardElevation,
    double? iconSmall,
    double? iconMedium,
    double? iconLarge,
    double? controlHeight,
    double? cardRadius,
    double? buttonRadius,
  }) {
    return AppDesignTokens(
      paddingSmall: paddingSmall ?? this.paddingSmall,
      paddingMedium: paddingMedium ?? this.paddingMedium,
      paddingLarge: paddingLarge ?? this.paddingLarge,
      borderRadiusSmall: borderRadiusSmall ?? this.borderRadiusSmall,
      borderRadiusMedium: borderRadiusMedium ?? this.borderRadiusMedium,
      borderRadiusLarge: borderRadiusLarge ?? this.borderRadiusLarge,
      cardElevation: cardElevation ?? this.cardElevation,
      iconSmall: iconSmall ?? this.iconSmall,
      iconMedium: iconMedium ?? this.iconMedium,
      iconLarge: iconLarge ?? this.iconLarge,
      controlHeight: controlHeight ?? this.controlHeight,
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
    );
  }

  @override
  ThemeExtension<AppDesignTokens> lerp(
    covariant ThemeExtension<AppDesignTokens>? other,
    double t,
  ) {
    if (other is! AppDesignTokens) return this;
    return AppDesignTokens(
      paddingSmall: lerpDouble(paddingSmall, other.paddingSmall, t)!,
      paddingMedium: lerpDouble(paddingMedium, other.paddingMedium, t)!,
      paddingLarge: lerpDouble(paddingLarge, other.paddingLarge, t)!,
      borderRadiusSmall:
          lerpDouble(borderRadiusSmall, other.borderRadiusSmall, t)!,
      borderRadiusMedium:
          lerpDouble(borderRadiusMedium, other.borderRadiusMedium, t)!,
      borderRadiusLarge:
          lerpDouble(borderRadiusLarge, other.borderRadiusLarge, t)!,
      cardElevation: lerpDouble(cardElevation, other.cardElevation, t)!,
      iconSmall: lerpDouble(iconSmall, other.iconSmall, t)!,
      iconMedium: lerpDouble(iconMedium, other.iconMedium, t)!,
      iconLarge: lerpDouble(iconLarge, other.iconLarge, t)!,
      controlHeight: lerpDouble(controlHeight, other.controlHeight, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t)!,
    );
  }

  static double? lerpDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    a ??= 0.0;
    b ??= 0.0;
    return a + (b - a) * t;
  }
}

ColorScheme _lightScheme(Color primary) {
  return const ColorScheme.light().copyWith(
    primary: primary,
    onPrimary: AppBrandColors.white,
    primaryContainer: AppBrandColors.lightBurgundy,
    onPrimaryContainer: AppBrandColors.burgundy,
    secondary: AppBrandColors.goldDeep,
    onSecondary: AppBrandColors.burgundyDeep,
    secondaryContainer: AppBrandColors.goldMuted,
    onSecondaryContainer: AppBrandColors.burgundyDeep,
    tertiary: AppBrandColors.burgundyRose,
    onTertiary: AppBrandColors.white,
    tertiaryContainer: AppBrandColors.cream,
    onTertiaryContainer: AppBrandColors.burgundy,
    error: AppBrandColors.error,
    onError: AppBrandColors.white,
    errorContainer: AppBrandColors.errorContainer,
    onErrorContainer: AppBrandColors.onErrorContainer,
    surface: AppBrandColors.white,
    onSurface: AppBrandColors.darkText,
    onSurfaceVariant: AppBrandColors.neutralWarm,
    surfaceContainerLowest: AppBrandColors.white,
    surfaceContainerLow: const Color(0xFFFFFDF7),
    surfaceContainer: AppBrandColors.cream,
    surfaceContainerHigh: AppBrandColors.creamDeep,
    surfaceContainerHighest: AppBrandColors.creamDeeper,
    outline: AppBrandColors.neutralWarmLight,
    outlineVariant: AppBrandColors.border,
    shadow: AppBrandColors.burgundyDeep,
    scrim: const Color(0xFF000000),
    inverseSurface: const Color(0xFF3A2A2E),
    onInverseSurface: AppBrandColors.cream,
    inversePrimary: AppBrandColors.goldSoft,
    surfaceTint: primary,
  );
}

ColorScheme _darkScheme() {
  return const ColorScheme.dark().copyWith(
    primary: AppBrandColors.gold,
    onPrimary: AppBrandColors.burgundyDeep,
    primaryContainer: AppBrandColors.burgundySoft,
    onPrimaryContainer: AppBrandColors.goldSoft,
    secondary: const Color(0xFFE7C77A),
    onSecondary: AppBrandColors.burgundyDeep,
    secondaryContainer: const Color(0xFF5A1429),
    onSecondaryContainer: const Color(0xFFFFE3B0),
    tertiary: const Color(0xFFD9A3B4),
    onTertiary: const Color(0xFF44202B),
    tertiaryContainer: const Color(0xFF5C2938),
    onTertiaryContainer: const Color(0xFFFFD9E3),
    error: AppBrandColors.errorDark,
    onError: const Color(0xFF690005),
    errorContainer: AppBrandColors.errorContainerDark,
    onErrorContainer: AppBrandColors.onErrorContainerDark,
    surface: AppBrandColors.darkSurface,
    onSurface: const Color(0xFFF7EDEF),
    onSurfaceVariant: AppBrandColors.inkMuted,
    surfaceContainerLowest: AppBrandColors.darkSurfaceLowest,
    surfaceContainerLow: AppBrandColors.darkSurfaceLow,
    surfaceContainer: AppBrandColors.darkSurfaceContainer,
    surfaceContainerHigh: AppBrandColors.darkSurfaceHigh,
    surfaceContainerHighest: AppBrandColors.darkSurfaceHighest,
    outline: AppBrandColors.darkOutline,
    outlineVariant: AppBrandColors.darkOutlineVariant,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: const Color(0xFFF7EDEF),
    onInverseSurface: const Color(0xFF3A2A2E),
    inversePrimary: AppBrandColors.burgundy,
    surfaceTint: AppBrandColors.gold,
  );
}

ThemeData _buildTheme(
  ColorScheme colorScheme,
  AppColorsExtension customColors,
) {
  final brightness = colorScheme.brightness;
  final isDark = brightness == Brightness.dark;
  final textTheme = buildTextTheme().apply(
    bodyColor: colorScheme.onSurface,
    displayColor: colorScheme.onSurface,
  );

  const buttonBorder = Radius.circular(14);
  const cardRadius = Radius.circular(20);
  const inputRadius = Radius.circular(14);
  const dialogRadius = Radius.circular(26);

  final overlayStyle = isDark
      ? SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: colorScheme.surface,
          systemNavigationBarIconBrightness: Brightness.light,
        )
      : SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: colorScheme.surface,
          systemNavigationBarIconBrightness: Brightness.dark,
        );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    primaryColor: colorScheme.primary,
    colorScheme: colorScheme,
    textTheme: textTheme,
    visualDensity: VisualDensity.standard,
    splashFactory: InkSparkle.splashFactory,
    focusColor: customColors.focus.withValues(alpha: 0.16),
    hoverColor: customColors.hover,
    disabledColor: customColors.disabled,
    dividerColor: customColors.divider,
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
    extensions: [
      customColors,
      AppDesignTokens.fallback,
    ],
    dividerTheme: DividerThemeData(
      color: customColors.divider,
      thickness: 1,
      space: 1,
    ),
    iconTheme: IconThemeData(
      color: colorScheme.onSurface,
      size: AppDesignTokens.fallback.iconMedium,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: true,
      scrolledUnderElevation: 0.5,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: overlayStyle,
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
        size: AppDesignTokens.fallback.iconMedium,
      ),
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        disabledBackgroundColor: customColors.disabled,
        disabledForegroundColor: customColors.onDisabled,
        minimumSize: const Size(88, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        elevation: 0,
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(buttonBorder),
        ),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return customColors.pressed;
          if (states.contains(WidgetState.hovered)) return customColors.hover;
          return null;
        }),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(buttonBorder),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(88, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        foregroundColor: colorScheme.primary,
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(buttonBorder),
        ),
        side: BorderSide(color: colorScheme.outline, width: 1.2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(88, 44),
        foregroundColor: colorScheme.primary,
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(cardRadius),
      ),
      color: colorScheme.surfaceContainerLow,
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: colorScheme.surfaceContainerLowest,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(inputRadius),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(inputRadius),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(inputRadius),
        borderSide: BorderSide(color: customColors.disabled),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(inputRadius),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(inputRadius),
        borderSide: BorderSide(color: colorScheme.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(inputRadius),
        borderSide: BorderSide(color: colorScheme.error, width: 1.8),
      ),
      floatingLabelStyle: textTheme.labelMedium?.copyWith(
        color: colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      errorStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.error,
        height: 1.3,
      ),
      helperStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      errorMaxLines: 2,
      prefixIconColor: colorScheme.onSurfaceVariant,
      suffixIconColor: colorScheme.onSurfaceVariant,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      height: 76,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          size: AppDesignTokens.fallback.iconMedium,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
          );
        }
        return textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.primaryContainer,
      labelType: NavigationRailLabelType.all,
      unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
      selectedIconTheme: IconThemeData(color: colorScheme.primary),
      unselectedLabelTextStyle: textTheme.labelSmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      selectedLabelTextStyle: textTheme.labelSmall?.copyWith(
        color: colorScheme.primary,
        fontWeight: FontWeight.w700,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorColor: colorScheme.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: customColors.divider,
      labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: textTheme.titleSmall,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 2,
      focusElevation: 2,
      hoverElevation: 4,
      highlightElevation: 4,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      side: BorderSide(color: colorScheme.outlineVariant),
      backgroundColor: colorScheme.surfaceContainerLow,
      selectedColor: colorScheme.primaryContainer,
      disabledColor: customColors.disabled,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: textTheme.labelMedium?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(
        color: colorScheme.onPrimaryContainer,
        fontWeight: FontWeight.w600,
      ),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      visualDensity: VisualDensity.comfortable,
      textColor: colorScheme.onSurface,
      iconColor: colorScheme.onSurfaceVariant,
      titleTextStyle: textTheme.titleMedium?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      side: BorderSide(color: colorScheme.outline, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return Colors.transparent;
      }),
      checkColor: WidgetStatePropertyAll(colorScheme.onPrimary),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return customColors.onDisabled;
        }
        return states.contains(WidgetState.selected)
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant;
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colorScheme.primary,
      inactiveTrackColor: colorScheme.surfaceContainerHighest,
      thumbColor: colorScheme.primary,
      overlayColor: customColors.focus.withValues(alpha: 0.12),
      trackHeight: 4,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.surfaceContainerHighest,
      circularTrackColor: colorScheme.surfaceContainerHighest,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colorScheme.primary,
      selectionColor: colorScheme.primary.withValues(alpha: 0.22),
      selectionHandleColor: colorScheme.primary,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.onPrimary;
        return colorScheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return colorScheme.surfaceContainerHighest;
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      elevation: 4,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onInverseSurface,
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(dialogRadius),
      ),
      elevation: 0,
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: true,
      elevation: 0,
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: colorScheme.surface,
      dragHandleColor: colorScheme.outlineVariant,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: WidgetStateProperty.all(0),
      backgroundColor: WidgetStateProperty.all(colorScheme.surfaceContainerLow),
      shape: WidgetStateProperty.all(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 16),
      ),
      hintStyle: WidgetStateProperty.all(
        textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
      textStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: colorScheme.primaryContainer,
        selectedForegroundColor: colorScheme.onPrimaryContainer,
        foregroundColor: colorScheme.onSurfaceVariant,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: textTheme.labelSmall?.copyWith(
        color: colorScheme.onInverseSurface,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      textStyle: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainerLow,
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: colorScheme.primary,
      collapsedIconColor: colorScheme.onSurfaceVariant,
      textColor: colorScheme.primary,
      collapsedTextColor: colorScheme.onSurface,
      shape: const RoundedRectangleBorder(),
      collapsedShape: const RoundedRectangleBorder(),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(
        colorScheme.onSurface.withValues(alpha: 0.25),
      ),
      radius: const Radius.circular(8),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _AppPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: _AppPageTransitionsBuilder(),
        TargetPlatform.linux: _AppPageTransitionsBuilder(),
      },
    ),
  );
}

ThemeData buildLightTheme({required String primaryColorHex}) {
  final primary = primaryColorHex.isNotEmpty
      ? _colorFromHex(primaryColorHex)
      : AppBrandColors.burgundy;
  return _buildTheme(_lightScheme(primary), AppPalettes.light);
}

ThemeData buildDarkTheme({required String primaryColorHex}) {
  return _buildTheme(_darkScheme(), AppPalettes.dark);
}

CupertinoThemeData buildCupertinoTheme({required String primaryColorHex}) {
  final primary = primaryColorHex.isNotEmpty
      ? _colorFromHex(primaryColorHex)
      : AppBrandColors.burgundy;

  return CupertinoThemeData(
    applyThemeToAll: true,
    primaryColor: primary,
    primaryContrastingColor: CupertinoColors.white,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppBrandColors.white,
    barBackgroundColor: AppBrandColors.cream,
    textTheme: CupertinoTextThemeData(
      primaryColor: primary,
      textStyle: const TextStyle(fontSize: 17),
      actionTextStyle: TextStyle(
        color: primary,
        fontSize: 17,
        fontWeight: FontWeight.w400,
      ),
      navTitleTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 17,
      ),
      navLargeTitleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 34,
      ),
      tabLabelTextStyle: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
      pickerTextStyle: const TextStyle(fontSize: 21),
      dateTimePickerTextStyle: const TextStyle(fontSize: 21),
    ),
  );
}

class _AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.02, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
