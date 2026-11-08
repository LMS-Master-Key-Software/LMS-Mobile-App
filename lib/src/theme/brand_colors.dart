import 'package:flutter/material.dart';

/// Master Key Academy brand palette.
///
/// The first four values are the supplied approximate brand interpretation.
/// Supporting tokens are derived for surfaces, borders, and states.
abstract final class AppBrandColors {
  AppBrandColors._();

  /// Academy Gold — accent, highlights, premium emphasis.
  static const Color gold = Color(0xFFF0CA68);

  /// Deep Burgundy — primary actions, headings, navigation.
  static const Color burgundy = Color(0xFF450E20);

  /// Pure White — main light background.
  static const Color white = Color(0xFFFFFFFF);

  /// Dark Text — primary readable text.
  static const Color darkText = Color(0xFF21181B);

  /// Light Cream — subtle warm surface.
  static const Color cream = Color(0xFFFFF8E8);

  /// Light Burgundy — subtle selected background.
  static const Color lightBurgundy = Color(0xFFF5E9ED);

  /// Neutral border.
  static const Color border = Color(0xFFE9E1E2);

  // Derived supporting shades.
  static const Color burgundyDeep = Color(0xFF320914);
  static const Color burgundySoft = Color(0xFF6E1B35);
  static const Color burgundyRose = Color(0xFF8A3B55);
  static const Color goldDeep = Color(0xFFC9A24A);
  static const Color goldSoft = Color(0xFFF7E2A8);
  static const Color goldMuted = Color(0xFFFFF3D0);
  static const Color creamDeep = Color(0xFFF7EFDF);
  static const Color creamDeeper = Color(0xFFF0E7D8);
  static const Color neutralWarm = Color(0xFF6B5A5E);
  static const Color neutralWarmLight = Color(0xFF8C7A7E);
  static const Color inkMuted = Color(0xFFD6C2C6);

  static const Color darkSurface = Color(0xFF1A1214);
  static const Color darkSurfaceLowest = Color(0xFF120C0E);
  static const Color darkSurfaceLow = Color(0xFF221619);
  static const Color darkSurfaceContainer = Color(0xFF2A1B1F);
  static const Color darkSurfaceHigh = Color(0xFF332126);
  static const Color darkSurfaceHighest = Color(0xFF3E2930);
  static const Color darkOutline = Color(0xFF8A7378);
  static const Color darkOutlineVariant = Color(0xFF4A3339);

  static const Color success = Color(0xFF168568);
  static const Color successContainer = Color(0xFFDDF3EB);
  static const Color onSuccessContainer = Color(0xFF075B46);
  static const Color warning = Color(0xFF8A5A00);
  static const Color warningContainer = Color(0xFFFFF1D4);
  static const Color onWarningContainer = Color(0xFF684300);
  static const Color info = Color(0xFF4A5C8A);
  static const Color infoContainer = Color(0xFFE8ECF8);
  static const Color onInfoContainer = Color(0xFF253457);
  static const Color error = Color(0xFFB3261E);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410E0B);

  static const Color successDark = Color(0xFF81D7BA);
  static const Color onSuccessDark = Color(0xFF003A2C);
  static const Color successContainerDark = Color(0xFF075B46);
  static const Color onSuccessContainerDark = Color(0xFFC5F0E2);
  static const Color warningDark = Color(0xFFFFC56E);
  static const Color onWarningDark = Color(0xFF402900);
  static const Color warningContainerDark = Color(0xFF684300);
  static const Color onWarningContainerDark = Color(0xFFFFE3AE);
  static const Color infoDark = Color(0xFFB9C4EF);
  static const Color onInfoDark = Color(0xFF1E2946);
  static const Color infoContainerDark = Color(0xFF2F3D63);
  static const Color onInfoContainerDark = Color(0xFFDCE2FA);
  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color errorContainerDark = Color(0xFF93000A);
  static const Color onErrorContainerDark = Color(0xFFFFDAD6);

  static const Color overlayLight = Color(0x99320914);
  static const Color overlayDark = Color(0xCC000000);
}
