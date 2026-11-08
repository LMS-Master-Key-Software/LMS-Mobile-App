import 'package:flutter/material.dart';

/// Predefined box shadows aligned with the Master Key Academy brand.
///
/// Usage:
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     boxShadow: AppShadows.card,
///   ),
/// )
/// ```
abstract final class AppShadows {
  AppShadows._();

  /// No shadow — flat, tonal surface (elevation 0).
  static const List<BoxShadow> none = [];

  /// Minimal shadow — barely lifted surfaces (elevation 1).
  static const List<BoxShadow> subtle = [
    BoxShadow(
      color: Color(0x0F450E20),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  /// Card shadow — clearly elevated content (elevation 2–3).
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x14450E20),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0A450E20),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  /// Elevated shadow — significantly raised surface (elevation 6–8).
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x1F450E20),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0F450E20),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  /// Modal shadow — overlay surfaces, dialogs, bottom sheets (elevation 12+).
  static const List<BoxShadow> modal = [
    BoxShadow(
      color: Color(0x29450E20),
      blurRadius: 36,
      offset: Offset(0, 14),
    ),
    BoxShadow(
      color: Color(0x14450E20),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  /// Gold glow used sparingly for premium emphasis.
  static const List<BoxShadow> goldGlow = [
    BoxShadow(
      color: Color(0x33F0CA68),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Brand accent shadow for primary actions.
  static const List<BoxShadow> burgundyGlow = [
    BoxShadow(
      color: Color(0x33450E20),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];
}
