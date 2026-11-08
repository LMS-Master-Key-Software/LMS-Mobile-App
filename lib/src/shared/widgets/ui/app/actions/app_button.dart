import '../../../../../imports/imports.dart';

/// A fully themed button supporting all [ButtonVariant]s and [ButtonSize]s.
///
/// Renders Material or Cupertino based on [platform] / [AppPlatformScope].
///
/// Usage:
/// ```dart
/// AppButton(
///   label: 'Save',
///   onPressed: _save,
///   variant: ButtonVariant.primary,
///   height: ButtonSize.large,
///   isLoading: state.isLoading,
/// )
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.color,
    this.textColor,
    this.height = ButtonSize.medium,
    this.width,
    this.isLoading = false,
    this.isSuccess = false,
    this.isFullWidth = false,
    this.prefixIcon,
    this.suffixIcon,
    this.platform,
    this.pill = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final Color? color;
  final Color? textColor;
  final ButtonSize height;
  final ButtonSize? width;
  final bool isLoading;
  final bool isSuccess;
  final bool isFullWidth;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final AppPlatformStyle? platform;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final useCupertino = context.resolveCupertinoUi(platform);
    final cs = context.theme.colorScheme;
    final appColors = context.theme.extension<AppColorsExtension>()!;
    final isDisabled = onPressed == null || isLoading;

    final double buttonHeight = switch (height) {
      ButtonSize.small => 44.h,
      ButtonSize.medium => 48.h,
      ButtonSize.large => 56.h,
    };

    final double? buttonWidth = switch (width) {
      ButtonSize.small => 100.w,
      ButtonSize.medium => 150.w,
      ButtonSize.large => 200.w,
      null => null,
    };

    final double horizontalPadding = switch (height) {
      ButtonSize.small => 12.w,
      ButtonSize.medium => 20.w,
      ButtonSize.large => 28.w,
    };

    final double? fontSize = switch (height) {
      ButtonSize.small => context.textTheme.labelMedium?.fontSize,
      ButtonSize.medium => context.textTheme.labelLarge?.fontSize,
      ButtonSize.large => context.textTheme.titleSmall?.fontSize,
    };
    final scaledFontSize = MediaQuery.textScalerOf(context)
        .scale(fontSize ?? context.textTheme.labelLarge?.fontSize ?? 14);
    final minButtonHeight = buttonHeight > scaledFontSize * 2.6 + AppSpacing.md
        ? buttonHeight
        : scaledFontSize * 2 + AppSpacing.md;

    final (bg, fg, border) = switch (variant) {
      ButtonVariant.primary => (
          isDisabled ? cs.surfaceContainerHighest : color ?? cs.primary,
          isDisabled ? cs.onSurfaceVariant : textColor ?? cs.onPrimary,
          null
        ),
      ButtonVariant.secondary => (
          cs.secondaryContainer,
          textColor ?? cs.onSecondaryContainer,
          null,
        ),
      ButtonVariant.outline => (
          Colors.transparent,
          textColor ?? cs.primary,
          BorderSide(color: cs.outline, width: 1.5),
        ),
      ButtonVariant.ghost => (
          Colors.transparent,
          textColor ?? cs.primary,
          null
        ),
      ButtonVariant.danger => (cs.error, textColor ?? cs.onError, null),
      ButtonVariant.success => (
          appColors.success,
          textColor ?? appColors.onSuccess,
          null,
        ),
    };

    final child = AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppDurations.fast,
      switchInCurve: AppCurves.decelerate,
      child: isLoading
          ? SizedBox(
              key: const ValueKey('loader'),
              width: 20.w,
              height: 20.h,
              child: useCupertino
                  ? CupertinoActivityIndicator(color: fg)
                  : CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : isSuccess
              ? Row(
                  key: const ValueKey('success'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSuccessCheck(
                      size: 20.w,
                      color: appColors.onGold,
                      background: appColors.gold,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade,
                        style: context.textTheme.labelLarge?.copyWith(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  key: const ValueKey('content'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (prefixIcon != null) ...[
                      prefixIcon!,
                      SizedBox(width: 8.w),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade,
                        style: context.textTheme.labelLarge?.copyWith(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                    if (suffixIcon != null) ...[
                      SizedBox(width: 8.w),
                      suffixIcon!,
                    ],
                  ],
                ),
    );

    final sized = SizedBox(
      width: isFullWidth ? double.infinity : buttonWidth,
      height: minButtonHeight,
      child: useCupertino
          ? CupertinoButton(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              color: variant == ButtonVariant.outline ||
                      variant == ButtonVariant.ghost
                  ? null
                  : bg,
              borderRadius: pill ? AppBorders.full : AppBorders.button,
              onPressed: isDisabled ? null : onPressed,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: fg),
                child: child,
              ),
            )
          : TextButton(
              onPressed: isDisabled ? null : onPressed,
              style: TextButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                shape: border != null
                    ? RoundedRectangleBorder(
                        borderRadius:
                            pill ? AppBorders.full : AppBorders.button,
                        side: border,
                      )
                    : RoundedRectangleBorder(
                        borderRadius:
                            pill ? AppBorders.full : AppBorders.button,
                      ),
              ),
              child: child,
            ),
    );

    return Semantics(
      button: true,
      enabled: !isDisabled,
      label: label,
      onTap: isDisabled ? null : onPressed,
      child: ExcludeSemantics(child: PressableScale(child: sized)),
    );
  }
}
