import 'dart:async';

import 'package:cources/src/imports/imports.dart';

class AssessmentCountdown extends StatefulWidget {
  const AssessmentCountdown({
    super.key,
    required this.expiresAt,
    required this.onExpired,
  });

  final DateTime expiresAt;
  final VoidCallback onExpired;

  @override
  State<AssessmentCountdown> createState() => _AssessmentCountdownState();
}

class _AssessmentCountdownState extends State<AssessmentCountdown> {
  Timer? _timer;
  late Duration _remaining;
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _remaining = _calculate();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(AssessmentCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) {
      _reported = false;
      _tick();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _calculate() {
    final remaining = widget.expiresAt.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void _tick() {
    if (!mounted) return;
    final remaining = _calculate();
    setState(() => _remaining = remaining);
    if (remaining == Duration.zero && !_reported) {
      _reported = true;
      widget.onExpired();
    }
  }

  String get _label {
    final totalSeconds = _remaining.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String two(int value) => value.toString().padLeft(2, '0');
    return hours > 0
        ? '${two(hours)}:${two(minutes)}:${two(seconds)}'
        : '${two(minutes)}:${two(seconds)}';
  }

  @override
  Widget build(BuildContext context) {
    final urgent = _remaining <= const Duration(minutes: 2);
    final color = urgent ? context.colors.error : context.colors.primary;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppBorders.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: AppSpacing.md, color: color),
          SizedBox(width: AppSpacing.xs),
          Text(
            _label,
            style: context.textTheme.titleSmall?.copyWith(
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
