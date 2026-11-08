import 'dart:async';
import 'dart:math' as math;

import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/domain/video_provider_config.dart';
import 'package:cources/src/features/onboarding/data/onboarding_preferences.dart';
import 'package:cources/src/features/splash/domain/startup_destination.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/widgets/brand/brand_mark.dart';
import 'package:cources/src/theme/app_curves.dart';
import 'package:cources/src/theme/app_spacing.dart';
import 'package:cources/src/theme/brand_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.preferences,
    this.minimumDuration,
    this.sessionTimeout = const Duration(seconds: 6),
  });

  final OnboardingPreferences? preferences;
  final Duration? minimumDuration;
  final Duration sessionTimeout;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _ambient;
  late final AnimationController _loader;
  late final OnboardingPreferences _preferences;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _brandFade;
  late final Animation<Offset> _brandSlide;
  late final Animation<double> _taglineFade;
  late final Animation<double> _loaderFade;

  bool _started = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences ?? OnboardingPreferences();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _loader = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    final intro = CurvedAnimation(
      parent: _intro,
      curve: AppCurves.decelerate,
    );
    _logoFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, 0.34, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.82, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0, 0.44, curve: AppCurves.easeOutBack),
      ),
    );
    _brandFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.22, 0.56, curve: Curves.easeOut),
    );
    _brandSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: intro,
        curve: const Interval(0.18, 0.62, curve: AppCurves.decelerate),
      ),
    );
    _taglineFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.42, 0.74, curve: Curves.easeOut),
    );
    _loaderFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.62, 1, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  Future<void> _begin() async {
    if (!mounted) return;

    final minimum = widget.minimumDuration ??
        (_reduceMotion
            ? const Duration(milliseconds: 300)
            : const Duration(milliseconds: 900));

    if (_reduceMotion) {
      _intro.value = 1;
    } else {
      _intro.forward();
      _ambient.repeat(reverse: true);
      _loader.repeat();
    }

    _removeNativeSplash();

    final startedAt = DateTime.now();
    if (VideoProviderConfig.youtubeDemoEnabled) {
      final remaining = minimum - DateTime.now().difference(startedAt);
      if (remaining > Duration.zero) await Future<void>.delayed(remaining);
      if (mounted) context.go(AppRoutes.youtubeDemo);
      return;
    }

    final sessionBloc = context.read<SessionBloc>();
    final candidateBloc = context.read<CandidateCubit>();
    final onboardingComplete = await _preferences.isComplete();
    var session = await _waitForSession(sessionBloc);
    if (session is SessionUnknown) {
      session = const SessionUnauthenticated();
    }

    final destination = resolveStartupDestination(
      session: session,
      onboardingComplete: onboardingComplete,
      candidate: candidateBloc.state,
    );

    if (destination is StartupWaiting) return;

    final elapsed = DateTime.now().difference(startedAt);
    final remaining = minimum - elapsed;
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);

    if (!mounted || destination is! StartupRoute) return;

    context.go(destination.location);
  }

  Future<SessionState> _waitForSession(SessionBloc bloc) async {
    if (bloc.state is! SessionUnknown) return bloc.state;
    try {
      return await bloc.stream
          .firstWhere((state) => state is! SessionUnknown)
          .timeout(widget.sessionTimeout);
    } on TimeoutException {
      return bloc.state;
    } catch (_) {
      return const SessionUnauthenticated();
    }
  }

  void _removeNativeSplash() {
    final delay =
        _reduceMotion ? Duration.zero : const Duration(milliseconds: 220);
    Future<void>.delayed(delay, FlutterNativeSplash.remove);
  }

  @override
  void dispose() {
    _intro.dispose();
    _ambient.dispose();
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoSize =
        math.min(size.width * 0.245, 112).clamp(84, 112).toDouble();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: _SplashBackdrop(
        ambient: _ambient,
        reduceMotion: _reduceMotion,
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: Alignment.center,
                child: _LogoStage(
                  size: logoSize,
                  fade: _logoFade,
                  scale: _logoScale,
                  ambient: _ambient,
                  reduceMotion: _reduceMotion,
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.22),
                child: FadeTransition(
                  opacity: _brandFade,
                  child: SlideTransition(
                    position: _brandSlide,
                    child: BrandWordmark(
                      titleSize: size.width < 360 ? 22 : 27,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.31),
                child: FadeTransition(
                  opacity: _taglineFade,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Text(
                      'splash.tagline'.tr(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.9),
                child: FadeTransition(
                  opacity: _loaderFade,
                  child: _SplashLoader(
                    animation: _loader,
                    reduceMotion: _reduceMotion,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoStage extends StatelessWidget {
  const _LogoStage({
    required this.size,
    required this.fade,
    required this.scale,
    required this.ambient,
    required this.reduceMotion,
  });

  final double size;
  final Animation<double> fade;
  final Animation<double> scale;
  final Animation<double> ambient;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        child: SizedBox(
          width: size * 2.2,
          height: size * 2.2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: ambient,
                builder: (context, child) {
                  final pulse =
                      reduceMotion ? 0.5 : (ambient.value - 0.5).abs() * 2;
                  return Transform.scale(
                    scale: 0.94 + pulse * 0.08,
                    child: Container(
                      width: size * 1.62,
                      height: size * 1.62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppBrandColors.burgundy
                                .withValues(alpha: 0.17 + pulse * 0.04),
                            AppBrandColors.creamDeep.withValues(alpha: 0.06),
                            Colors.transparent,
                          ],
                          stops: const [0, 0.62, 1],
                        ),
                      ),
                    ),
                  );
                },
              ),
              Container(
                width: size * 1.34,
                height: size * 1.34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.08),
                  ),
                ),
              ),
              BrandMark(size: size),
              Positioned(
                right: size * 0.34,
                top: size * 0.18,
                child: _Sparkle(
                  size: size * 0.18,
                  color: AppBrandColors.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashLoader extends StatelessWidget {
  const _SplashLoader({
    required this.animation,
    required this.reduceMotion,
  });

  final Animation<double> animation;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 7),
                  _LoadingDot(
                    active:
                        reduceMotion || (animation.value * 6).floor() % 3 == i,
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          'splash.preparing'.tr(),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.3,
              ),
        ),
      ],
    );
  }
}

class _LoadingDot extends StatelessWidget {
  const _LoadingDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: active ? 18 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: active
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _SplashBackdrop extends StatelessWidget {
  const _SplashBackdrop({
    required this.ambient,
    required this.reduceMotion,
    required this.child,
  });

  final Animation<double> ambient;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: Theme.of(context).brightness == Brightness.dark
              ? const [
                  AppBrandColors.darkSurfaceLowest,
                  AppBrandColors.darkSurface,
                  AppBrandColors.darkSurfaceHigh,
                ]
              : const [
                  AppBrandColors.white,
                  AppBrandColors.cream,
                  AppBrandColors.creamDeep,
                ],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -110,
            right: -80,
            child: _GlowBlob(
              size: 280,
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: _GlowBlob(
              size: 250,
              color: AppBrandColors.burgundyRose.withValues(alpha: 0.16),
            ),
          ),
          AnimatedBuilder(
            animation: ambient,
            builder: (context, _) {
              final drift = reduceMotion ? 0.0 : (ambient.value - 0.5) * 18;
              return Stack(
                children: [
                  Positioned(
                    top: 120 + drift,
                    left: 28,
                    child: const _SoftOrb(size: 9, opacity: 0.35),
                  ),
                  Positioned(
                    top: 210 - drift * 0.6,
                    right: 38,
                    child: const _SoftOrb(size: 5, opacity: 0.5),
                  ),
                  Positioned(
                    bottom: 180 + drift,
                    right: 54,
                    child: _Sparkle(
                      size: 17,
                      color: AppBrandColors.gold.withValues(alpha: 0.55),
                    ),
                  ),
                  Positioned(
                    bottom: 260 - drift * 0.5,
                    left: 44,
                    child: ToothGlyph(
                      size: 25,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.22),
                      strokeWidth: 1.3,
                    ),
                  ),
                ],
              );
            },
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _SoftOrb extends StatelessWidget {
  const _SoftOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SparklePainter(color)),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final path = Path()
      ..moveTo(center.dx, 0)
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        size.width,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        center.dx,
        size.height,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        0,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        center.dx,
        0,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color;
}
