import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_curves.dart';
import '../../../theme/app_durations.dart';

/// Adds restrained press feedback to tappable surfaces without owning the tap.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.98,
    this.haptic = false,
  });

  final Widget child;
  final bool enabled;
  final double scale;
  final bool haptic;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
    if (value && widget.haptic) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: reduceMotion ? Duration.zero : AppDurations.fast,
        curve: AppCurves.smooth,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides a child in on first mount. Existing children stay put on
/// later rebuilds, so lists only animate genuinely new content.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.step = const Duration(milliseconds: 45),
    this.duration = const Duration(milliseconds: 280),
    this.offset = 0.045,
  });

  final Widget child;
  final int index;
  final Duration step;
  final Duration duration;
  final double offset;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.decelerate,
    );
    _fade = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offset),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final delay = widget.step * widget.index.clamp(0, 10);
    _delayTimer = Timer(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Gently shifts media against the page scroll inside a clipped box.
///
/// Intended for covers and hero headers already constrained to a fixed size;
/// it never changes layout, clamps its own shift, and disables itself when the
/// platform asks for reduced motion.
class ParallaxMedia extends StatefulWidget {
  const ParallaxMedia({
    super.key,
    required this.child,
    this.factor = 0.14,
    this.scale = 1.08,
    this.maxShift = 0.06,
  });

  final Widget child;
  final double factor;
  final double scale;
  final double maxShift;

  @override
  State<ParallaxMedia> createState() => _ParallaxMediaState();
}

class _ParallaxMediaState extends State<ParallaxMedia> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (identical(position, _position)) return;
    _position?.removeListener(_onScroll);
    _position = position;
    _position?.addListener(_onScroll);
  }

  void _onScroll() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;
    if (position == null ||
        !position.hasPixels ||
        MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final height =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 0.0;
        final limit = height * widget.maxShift;
        final shift =
            (position.pixels * widget.factor).clamp(-limit, limit).toDouble();
        return ClipRect(
          child: Transform.translate(
            offset: Offset(0, shift),
            child: Transform.scale(scale: widget.scale, child: widget.child),
          ),
        );
      },
    );
  }
}

/// A short, one-shot bell shake with an animated unread badge.
class AnimatedNotificationBell extends StatefulWidget {
  const AnimatedNotificationBell({
    super.key,
    required this.unread,
    required this.onPressed,
    required this.tooltip,
    this.iconSize = 24,
  });

  final int unread;
  final VoidCallback onPressed;
  final String tooltip;
  final double iconSize;

  @override
  State<AnimatedNotificationBell> createState() =>
      _AnimatedNotificationBellState();
}

class _AnimatedNotificationBellState extends State<AnimatedNotificationBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedNotificationBell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.unread > oldWidget.unread &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = widget.unread > 0;
    return IconButton(
      tooltip: widget.tooltip,
      onPressed: widget.onPressed,
      icon: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final angle = math.sin(t * math.pi * 6) * (1 - t) * 0.14;
          return Transform.rotate(angle: angle, child: child);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              hasUnread
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none_rounded,
              size: widget.iconSize,
            ),
            Positioned(
              top: -5,
              right: -6,
              child: AnimatedScale(
                scale: hasUnread ? 1 : 0.6,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppDurations.fast,
                curve: AppCurves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: hasUnread ? 1 : 0,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppDurations.fast,
                  child: _UnreadBadge(
                    count: widget.unread,
                    colors: Theme.of(context).colorScheme,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, required this.colors});

  final int count;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colors.surface, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: colors.onPrimary,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

/// Reusable gold confirmation mark for completed actions.
class AnimatedSuccessCheck extends StatefulWidget {
  const AnimatedSuccessCheck({
    super.key,
    this.visible = true,
    this.size = 22,
    this.color,
    this.background,
  });

  final bool visible;
  final double size;
  final Color? color;
  final Color? background;

  @override
  State<AnimatedSuccessCheck> createState() => _AnimatedSuccessCheckState();
}

class _AnimatedSuccessCheckState extends State<AnimatedSuccessCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: widget.visible ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedSuccessCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.visible ? 1 : 0;
    } else if (widget.visible) {
      _controller.forward(from: 0);
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = widget.color ?? scheme.onPrimary;
    final background = widget.background ?? scheme.primary;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeOutBack.transform(_controller.value);
        return Opacity(
          opacity: _controller.value.clamp(0, 1),
          child: Transform.scale(scale: 0.7 + t * 0.3, child: child),
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child:
            Icon(Icons.check_rounded, size: widget.size * 0.62, color: color),
      ),
    );
  }
}
