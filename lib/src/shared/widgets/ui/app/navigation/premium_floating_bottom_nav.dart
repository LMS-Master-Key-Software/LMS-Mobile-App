import '../../../../../imports/imports.dart';

/// Floating bottom navigation with a restrained, theme-aware selected state.
///
/// Labels are intentionally supplied by the caller so screens can use
/// localized strings. Icons default to the five Master key academy destinations.
///
/// Usage:
/// ```dart
/// PremiumFloatingBottomNav(
///   selectedIndex: index,
///   labels: [
///     'medical.home'.tr(),
///     'dental.navMyLevel'.tr(),
///     'mvp.my_learning'.tr(),
///     'dental.discussions'.tr(),
///     'dental.navProfile'.tr(),
///   ],
///   onDestinationSelected: (i) => setState(() => index = i),
/// )
/// ```
class PremiumFloatingBottomNav extends StatelessWidget {
  const PremiumFloatingBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.labels,
    this.icons = defaultIcons,
    this.inactiveIcons,
  })  : assert(labels.length == icons.length),
        assert(inactiveIcons == null || labels.length == inactiveIcons.length);

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<String> labels;
  final List<IconData> icons;
  final List<IconData>? inactiveIcons;

  static const List<IconData> defaultIcons = <IconData>[
    Icons.home_rounded,
    Icons.school_rounded,
    Icons.play_circle_rounded,
    Icons.forum_rounded,
    Icons.person_rounded,
  ];

  static const double _barHeight = 72;
  static const double _compactBarHeight = 68;
  static const double _circleSize = 34;
  static const double _compactCircleSize = 32;
  static const double _iconSize = 20;
  static const double _compactIconSize = 18;
  static const double _indicatorWidth = 28;
  static const double _borderRadius = 24;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final compact = MediaQuery.sizeOf(context).width < 360;
    final textScaler = MediaQuery.textScalerOf(context);
    final colors = context.colors;

    final itemCount = labels.length;
    final normalizedIndex = selectedIndex.clamp(0, itemCount - 1);

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: AppSpacing.xs),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.ms,
          AppSpacing.sm,
          AppSpacing.ms,
          AppSpacing.sm,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(_borderRadius),
            border: Border.all(color: colors.outlineVariant),
            boxShadow: AppShadows.subtle,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              height: (compact ? _compactBarHeight : _barHeight) +
                  (textScaler.scale(12) - 12).clamp(0, 48),
              child: Row(
                children: [
                  for (var index = 0; index < itemCount; index++)
                    Expanded(
                      child: _PremiumNavItem(
                        index: index,
                        icon: icons[index],
                        inactiveIcon: inactiveIcons?[index] ?? icons[index],
                        label: labels[index],
                        active: normalizedIndex == index,
                        primary: colors.primary,
                        inactive: colors.onSurfaceVariant,
                        reduceMotion: reduceMotion,
                        compact: compact,
                        textScaler: textScaler,
                        onTap: () {
                          if (index == normalizedIndex) return;
                          HapticFeedback.selectionClick();
                          onDestinationSelected(index);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumNavItem extends StatelessWidget {
  const _PremiumNavItem({
    required this.index,
    required this.icon,
    required this.inactiveIcon,
    required this.label,
    required this.active,
    required this.primary,
    required this.inactive,
    required this.reduceMotion,
    required this.compact,
    required this.textScaler,
    required this.onTap,
  });

  final int index;
  final IconData icon;
  final IconData inactiveIcon;
  final String label;
  final bool active;
  final Color primary;
  final Color inactive;
  final bool reduceMotion;
  final bool compact;
  final TextScaler textScaler;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 340);

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion ? Duration.zero : _duration;
    final circleSize = compact
        ? PremiumFloatingBottomNav._compactCircleSize
        : PremiumFloatingBottomNav._circleSize;
    final iconSize = compact
        ? PremiumFloatingBottomNav._compactIconSize
        : PremiumFloatingBottomNav._iconSize;

    return Semantics(
      button: true,
      selected: active,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSlide(
                duration: duration,
                curve: AppCurves.easeOutBack,
                offset: active ? const Offset(0, -0.12) : Offset.zero,
                child: AnimatedScale(
                  duration: duration,
                  curve: AppCurves.easeOutBack,
                  scale: active ? 1.08 : 1,
                  child: AnimatedContainer(
                    key: ValueKey<String>('premium_nav_circle_$index'),
                    duration: duration,
                    curve: AppCurves.smooth,
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? primary : Colors.transparent,
                    ),
                    child: AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: AppCurves.easeOutBack,
                      switchOutCurve: AppCurves.smooth,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        active ? icon : inactiveIcon,
                        key: ValueKey<bool>(active),
                        size: iconSize,
                        color: active ? context.colors.onPrimary : inactive,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: compact ? 1 : 2),
              AnimatedContainer(
                key: ValueKey<String>('premium_nav_indicator_$index'),
                duration: duration,
                curve: AppCurves.smooth,
                width: active ? PremiumFloatingBottomNav._indicatorWidth : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              SizedBox(height: compact ? 3 : 4),
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: AppCurves.smooth,
                  style: (context.textTheme.labelSmall ?? const TextStyle())
                      .copyWith(
                    fontSize: compact ? 11 : 12,
                    height: 1.1,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? primary : inactive,
                  ),
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textScaler: textScaler,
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
