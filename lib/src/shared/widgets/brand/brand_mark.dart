import 'package:cources/src/config/app_brand.dart';
import 'package:cources/src/theme/brand_colors.dart';
import 'package:flutter/material.dart';

/// Typographic brand mark used until an approved logo is supplied.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    required this.size,
    this.showAccent = true,
  });

  final double size;
  final bool showAccent;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.29;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppBrandColors.burgundy, AppBrandColors.burgundySoft],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppBrandColors.gold.withValues(alpha: 0.55),
          width: size * 0.015,
        ),
        boxShadow: [
          BoxShadow(
            color: AppBrandColors.burgundy.withValues(alpha: 0.32),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: size * 0.13,
            top: size * 0.1,
            child: Container(
              width: size * 0.46,
              height: size * 0.22,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Text(
            'MK',
            style: TextStyle(
              color: AppBrandColors.gold,
              fontSize: size * 0.38,
              fontWeight: FontWeight.w800,
              letterSpacing: -size * 0.025,
              height: 1,
            ),
          ),
          if (showAccent)
            Positioned(
              right: size * 0.12,
              bottom: size * 0.12,
              child: Container(
                width: size * 0.135,
                height: size * 0.135,
                decoration: BoxDecoration(
                  color: AppBrandColors.gold,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppBrandColors.burgundyDeep,
                    width: size * 0.025,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Typographic wordmark paired with [BrandMark] where appropriate.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    super.key,
    this.titleSize = 24,
    this.alignment = CrossAxisAlignment.center,
    this.dark = true,
  });

  final double titleSize;
  final CrossAxisAlignment alignment;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final baseColor = dark ? colors.onSurface : colors.surface;
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: AppBrand.wordmarkPrimary,
                style: TextStyle(color: baseColor),
              ),
              TextSpan(
                text: AppBrand.wordmarkAccent,
                style: TextStyle(color: colors.primary),
              ),
            ],
          ),
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.start,
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -titleSize * 0.03,
            height: 1.05,
          ),
        ),
      ],
    );
  }
}

/// Reusable vector tooth glyph for illustration accents.
class ToothGlyph extends StatelessWidget {
  const ToothGlyph({
    super.key,
    this.size = 32,
    this.color = AppBrandColors.burgundy,
    this.strokeWidth = 2,
    this.filled = false,
  });

  final double size;
  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: ToothGlyphPainter(
        color: color,
        strokeWidth: strokeWidth,
        filled: filled,
      ),
    );
  }
}

class ToothGlyphPainter extends CustomPainter {
  const ToothGlyphPainter({
    required this.color,
    this.strokeWidth = 2,
    this.filled = false,
  });

  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.50, h * 0.12)
      ..cubicTo(w * 0.24, h * 0.00, w * 0.05, h * 0.18, w * 0.11, h * 0.43)
      ..cubicTo(w * 0.14, h * 0.59, w * 0.25, h * 0.61, w * 0.29, h * 0.82)
      ..cubicTo(w * 0.32, h * 0.98, w * 0.41, h * 0.98, w * 0.45, h * 0.82)
      ..cubicTo(w * 0.48, h * 0.70, w * 0.52, h * 0.70, w * 0.55, h * 0.82)
      ..cubicTo(w * 0.59, h * 0.98, w * 0.68, h * 0.98, w * 0.71, h * 0.82)
      ..cubicTo(w * 0.75, h * 0.61, w * 0.86, h * 0.59, w * 0.89, h * 0.43)
      ..cubicTo(w * 0.95, h * 0.18, w * 0.76, h * 0.00, w * 0.50, h * 0.12)
      ..close();

    final paint = Paint()
      ..color = filled ? color : color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);

    if (!filled) {
      final stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(ToothGlyphPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.filled != filled;
}
