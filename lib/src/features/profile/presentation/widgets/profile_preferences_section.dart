import 'package:cources/src/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:cources/src/imports/imports.dart';

/// Device-local appearance and language controls shown on the Profile tab.
class ProfilePreferencesSection extends StatelessWidget {
  const ProfilePreferencesSection({super.key});

  static const _englishLabel = 'English';
  static const _arabicLabel = 'العربية';
  static const _iconSize = 22.0;
  static const _iconBoxSize = 40.0;
  static const _contentGap = 14.0;
  static const _horizontalPadding = 16.0;
  static const _verticalPadding = 16.0;
  static const _dividerInset = _horizontalPadding + _iconBoxSize + _contentGap;

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();
    final isDark = themeCubit.isDark;
    final isArabic = context.locale.languageCode == 'ar';

    void toggleDark() {
      HapticFeedback.selectionClick();
      themeCubit.setDarkMode(!isDark);
    }

    void toggleLanguage() {
      HapticFeedback.selectionClick();
      _selectLanguage(
        context,
        isArabic ? const Locale('en') : const Locale('ar'),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: AppBorders.card,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: context.colors.surfaceContainerLowest,
        borderRadius: AppBorders.card,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: _horizontalPadding),
                child: Row(
                  children: [
                    SizedBox(
                      width: _iconBoxSize,
                      height: _iconBoxSize,
                      child: Center(
                        child: Icon(
                          Icons.tune_rounded,
                          size: _iconSize,
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: _contentGap),
                    Expanded(
                      child: Text(
                        'preferences.title'.tr(),
                        style: context.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              PreferenceToggleTile(
                icon: _AnimatedThemeIcon(isDark: isDark, size: _iconSize),
                title: 'preferences.darkMode'.tr(),
                subtitle: (isDark ? 'preferences.on' : 'preferences.off').tr(),
                toggled: isDark,
                onTap: toggleDark,
                trailing: _PreferenceSwitch(
                  value: isDark,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    themeCubit.setDarkMode(value);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: _dividerInset),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: context.colors.outlineVariant,
                ),
              ),
              PreferenceToggleTile(
                icon: Icon(
                  Icons.translate_rounded,
                  size: _iconSize,
                  color: context.colors.primary,
                ),
                title: 'preferences.language'.tr(),
                subtitle: isArabic ? _arabicLabel : _englishLabel,
                toggled: isArabic,
                onTap: toggleLanguage,
                trailing: _LanguagePill(
                  isArabic: isArabic,
                  onEnglish: () {
                    HapticFeedback.selectionClick();
                    _selectLanguage(context, const Locale('en'));
                  },
                  onArabic: () {
                    HapticFeedback.selectionClick();
                    _selectLanguage(context, const Locale('ar'));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectLanguage(BuildContext context, Locale locale) async {
    if (!context.mounted || context.locale == locale) return;
    await context.setLocale(locale);
  }
}

/// Shared row layout for both preference controls.
class PreferenceToggleTile extends StatelessWidget {
  const PreferenceToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    required this.toggled,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;
  final bool toggled;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final colors = context.colors;

    return Semantics(
      container: true,
      toggled: toggled,
      label: '$title, $subtitle',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ProfilePreferencesSection._horizontalPadding,
            ),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color:
                        colors.primary.withValues(alpha: isDark ? 0.15 : 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox(
                    width: ProfilePreferencesSection._iconBoxSize,
                    height: ProfilePreferencesSection._iconBoxSize,
                    child: Center(child: icon),
                  ),
                ),
                const SizedBox(
                  width: ProfilePreferencesSection._contentGap,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: context.textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.ms),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedThemeIcon extends StatelessWidget {
  const _AnimatedThemeIcon({required this.isDark, required this.size});

  final bool isDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppDurations.quick,
      switchInCurve: AppCurves.standard,
      switchOutCurve: AppCurves.standard,
      transitionBuilder: (child, animation) {
        final rotation = Tween<double>(begin: -0.25, end: 0).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: RotationTransition(turns: rotation, child: child),
        );
      },
      child: Icon(
        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        key: ValueKey(isDark),
        size: size,
        color: context.colors.primary,
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Switch(
      value: value,
      onChanged: onChanged,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      thumbColor: const WidgetStatePropertyAll(AppBrandColors.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? colors.primary
            : colors.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? Colors.transparent
            : colors.outlineVariant;
      }),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.isArabic,
    required this.onEnglish,
    required this.onArabic,
  });

  final bool isArabic;
  final VoidCallback onEnglish;
  final VoidCallback onArabic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 84,
        height: 32,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: AppBorders.full,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: ClipRRect(
            borderRadius: AppBorders.full,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedAlign(
                  alignment:
                      isArabic ? Alignment.centerRight : Alignment.centerLeft,
                  duration: AppDurations.quick,
                  curve: AppCurves.standard,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: AppBorders.full,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _PillOption(
                        label: 'EN',
                        selected: !isArabic,
                        onTap: onEnglish,
                      ),
                    ),
                    Expanded(
                      child: _PillOption(
                        label: 'ع',
                        selected: isArabic,
                        onTap: onArabic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillOption extends StatelessWidget {
  const _PillOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected
                ? context.colors.onPrimary
                : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
