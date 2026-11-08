import 'package:flutter/material.dart';

/// Reusable border radii and border shapes used across the app.
///
/// Usage:
/// ```dart
/// Container(decoration: BoxDecoration(borderRadius: AppBorders.md))
/// ```
abstract final class AppBorders {
  AppBorders._();

  // ── Border Radii ──────────────────────────────────────────────────────────

  /// 6 pt — subtle rounding, used for small chips, badges.
  static const BorderRadius xs = BorderRadius.all(Radius.circular(6));

  /// 10 pt — compact rounding for dense controls.
  static const BorderRadius sm = BorderRadius.all(Radius.circular(10));

  /// 14 pt — standard rounding for buttons, text fields.
  static const BorderRadius md = BorderRadius.all(Radius.circular(14));

  /// 20 pt — premium rounding for cards and panels.
  static const BorderRadius lg = BorderRadius.all(Radius.circular(20));

  /// 28 pt — extra large rounding for dialogs, feature cards.
  static const BorderRadius xl = BorderRadius.all(Radius.circular(28));

  /// 28 pt — Material 3 bottom sheet top radius.
  static const BorderRadius bottomSheet = BorderRadius.vertical(
    top: Radius.circular(28),
  );

  /// Fully circular (pill/stadium shape).
  static const BorderRadius full = BorderRadius.all(Radius.circular(999));

  // ── Semantic aliases ──────────────────────────────────────────────────────

  /// Default button border radius.
  static const BorderRadius button = md;

  /// Default card border radius.
  static const BorderRadius card = lg;

  /// Default input field border radius.
  static const BorderRadius input = md;

  /// Default dialog border radius.
  static const BorderRadius dialog = xl;

  // ── RoundedRectangleBorder shapes (for ShapeBorder APIs) ─────────────────

  /// Small rounded rectangle shape (10 pt).
  static const RoundedRectangleBorder shapeSm = RoundedRectangleBorder(
    borderRadius: sm,
  );

  /// Medium rounded rectangle shape (14 pt).
  static const RoundedRectangleBorder shapeMd = RoundedRectangleBorder(
    borderRadius: md,
  );

  /// Large rounded rectangle shape (20 pt).
  static const RoundedRectangleBorder shapeLg = RoundedRectangleBorder(
    borderRadius: lg,
  );

  /// Fully circular/stadium shape.
  static const StadiumBorder stadium = StadiumBorder();
}
