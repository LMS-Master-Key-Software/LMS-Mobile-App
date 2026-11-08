import 'dart:async';

import 'package:cources/src/features/onboarding/data/onboarding_preferences.dart';
import 'package:cources/src/features/onboarding/presentation/widgets/onboarding_illustrations.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/routing/route_access.dart';
import 'package:cources/src/shared/widgets/brand/brand_mark.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    this.preferences,
    this.replay = false,
    this.returnTo,
  });

  final OnboardingPreferences? preferences;
  final bool replay;
  final String? returnTo;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      titleKey: 'onboarding.journey_title',
      bodyKey: 'onboarding.journey_body',
      visual: OnboardingVisual.mentor,
      eyebrowKey: 'onboarding.eyebrow_learn',
    ),
    _OnboardingSlideData(
      titleKey: 'onboarding.protected_title',
      bodyKey: 'onboarding.protected_body',
      visual: OnboardingVisual.protectedLearning,
      eyebrowKey: 'onboarding.eyebrow_secure',
    ),
    _OnboardingSlideData(
      titleKey: 'onboarding.practice_title',
      bodyKey: 'onboarding.practice_body',
      visual: OnboardingVisual.practice,
      eyebrowKey: 'onboarding.eyebrow_achieve',
    ),
  ];

  late final PageController _controller;
  late final OnboardingPreferences _preferences;
  int _index = 0;
  bool _busy = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _preferences = widget.preferences ?? OnboardingPreferences();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _slides.length - 1;

  Future<void> _next() async {
    if (_isLast) {
      await _exit(AppRoutes.login);
      return;
    }
    final next = _index + 1;
    if (_reduceMotion) {
      _controller.jumpToPage(next);
    } else {
      await _controller.nextPage(
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _previous() async {
    if (_index == 0) return;
    HapticFeedback.selectionClick();
    if (_reduceMotion) {
      _controller.jumpToPage(_index - 1);
    } else {
      await _controller.previousPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _exit(String destination) async {
    if (_busy) return;
    setState(() => _busy = true);
    unawaited(_preferences.complete());

    if (widget.replay) {
      final returnTo = widget.returnTo;
      if (returnTo != null && RouteAccess.isSafeReturnLocation(returnTo)) {
        context.go(returnTo);
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.accountSettings);
      }
      return;
    }

    context.go(destination);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _index > 0) _previous();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: _OnboardingBackdrop(
          child: SafeArea(
            child: Column(
              children: [
                _TopBar(
                  index: _index,
                  replay: widget.replay,
                  onBack: _previous,
                  onSkip: () => _exit(
                    widget.replay ? AppRoutes.accountSettings : AppRoutes.login,
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    key: const Key('onboarding-page-view'),
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      HapticFeedback.selectionClick();
                      setState(() => _index = index);
                    },
                    itemBuilder: (context, index) {
                      return _Slide(
                        data: _slides[index],
                        index: index,
                        controller: _controller,
                        reduceMotion: _reduceMotion,
                      );
                    },
                  ),
                ),
                _BottomPanel(
                  index: _index,
                  count: _slides.length,
                  replay: widget.replay,
                  busy: _busy,
                  isLast: _isLast,
                  onPrimary: _next,
                  onSignIn: () => _exit(AppRoutes.login),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.data,
    required this.index,
    required this.controller,
    required this.reduceMotion,
  });

  final _OnboardingSlideData data;
  final int index;
  final PageController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final heroHeight =
            (constraints.maxHeight * 0.48).clamp(228.0, 356.0).toDouble();
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 4),
                AnimatedBuilder(
                  animation: controller,
                  builder: (context, child) {
                    var delta = 0.0;
                    if (controller.hasClients &&
                        controller.position.haveDimensions) {
                      delta = ((controller.page ?? index.toDouble()) - index)
                          .clamp(-1.0, 1.0)
                          .toDouble();
                    }
                    final motion = reduceMotion ? 0.0 : delta;
                    return Transform.translate(
                      offset: Offset(0, motion * 18),
                      child: Transform.scale(
                        scale: 1 - motion.abs() * 0.035,
                        child: Opacity(
                          opacity: (1 - motion.abs() * 0.22)
                              .clamp(0.0, 1.0)
                              .toDouble(),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: SizedBox(
                    height: heroHeight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: OnboardingIllustration(visual: data.visual),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      _Eyebrow(label: data.eyebrowKey.tr()),
                      const SizedBox(height: 14),
                      Semantics(
                        header: true,
                        child: Text(
                          data.titleKey.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                            height: 1.14,
                            letterSpacing: -0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Text(
                          data.bodyKey.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.52,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.index,
    required this.replay,
    required this.onBack,
    required this.onSkip,
  });

  final int index;
  final bool replay;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 14, 0),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: index > 0
                    ? Align(
                        key: const ValueKey('back'),
                        alignment: Alignment.centerLeft,
                        child: _CircleAction(
                          key: const Key('onboarding-back'),
                          icon: Directionality.of(context) == TextDirection.rtl
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          tooltip: 'onboarding.back'.tr(),
                          onTap: onBack,
                        ),
                      )
                    : const FittedBox(
                        key: ValueKey('brand'),
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _BrandLockup(),
                      ),
              ),
            ),
            TextButton(
              key: const Key('onboarding-skip'),
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(
                  replay ? 'onboarding.close'.tr() : 'onboarding.skip'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: 34),
        SizedBox(width: 9),
        BrandWordmark(titleSize: 17),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border:
                Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Tooltip(
            message: tooltip,
            child: Icon(icon,
                size: 19,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.index,
    required this.count,
    required this.replay,
    required this.busy,
    required this.isLast,
    required this.onPrimary,
    required this.onSignIn,
  });

  final int index;
  final int count;
  final bool replay;
  final bool busy;
  final bool isLast;
  final VoidCallback onPrimary;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final label = replay
        ? (isLast ? 'onboarding.done'.tr() : 'onboarding.next'.tr())
        : (isLast ? 'auth.sign_in'.tr() : 'onboarding.next'.tr());
    final forward = Directionality.of(context) == TextDirection.rtl
        ? Icons.arrow_back_rounded
        : Icons.arrow_forward_rounded;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PageIndicator(index: index, count: count),
              const SizedBox(height: 18),
              _PrimaryCta(
                key: isLast
                    ? const Key('onboarding-get-started')
                    : const Key('onboarding-next'),
                label: label,
                busy: busy,
                icon: replay && isLast ? Icons.check_rounded : forward,
                onTap: busy ? null : onPrimary,
              ),
              const SizedBox(height: 6),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
                child: !replay && isLast
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'onboarding.already_account'.tr(),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontSize: 13.5,
                              ),
                            ),
                            TextButton(
                              key: const Key('onboarding-sign-in'),
                              onPressed: busy ? null : onSignIn,
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    Theme.of(context).colorScheme.primary,
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                              ),
                              child: Text('auth.sign_in'.tr()),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(height: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${index + 1} / $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var item = 0; item < count; item++) ...[
            if (item > 0) const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: item == index ? 34 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: item == index
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(99),
                boxShadow: item == index
                    ? [
                        BoxShadow(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFF0CA68),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryCta extends StatelessWidget {
  const _PrimaryCta({
    super.key,
    required this.label,
    required this.busy,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool busy;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: enabled ? 1 : 0.62,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.28),
                      blurRadius: 22,
                      offset: const Offset(0, 9),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF450E20), Color(0xFF6E1B35)],
                ),
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(18),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 58),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: busy
                                ? const SizedBox(
                                    key: ValueKey('busy'),
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    key: ValueKey(label),
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          label,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.1,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Icon(
                                        icon,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingBackdrop extends StatelessWidget {
  const _OnboardingBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  colors.surface,
                  colors.surfaceContainerLow,
                  colors.surfaceContainer
                ]
              : [
                  colors.surface,
                  colors.surfaceContainer,
                  colors.surfaceContainerHigh
                ],
          stops: const [0, 0.48, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -130,
            right: -110,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withValues(alpha: 0.52),
              ),
            ),
          ),
          Positioned(
            top: 140,
            left: -90,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.045),
              ),
            ),
          ),
          Positioned(
            top: 62,
            left: 42,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFFF0CA68).withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 180,
            right: 34,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.23),
                shape: BoxShape.circle,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.titleKey,
    required this.bodyKey,
    required this.visual,
    required this.eyebrowKey,
  });

  final String titleKey;
  final String bodyKey;
  final OnboardingVisual visual;
  final String eyebrowKey;
}
