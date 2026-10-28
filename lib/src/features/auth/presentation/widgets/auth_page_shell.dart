import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';

class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    super.key,
    required this.child,
    this.showBack = false,
    this.showBrandHeader = false,
    this.onBack,
    this.fallbackLocation = AppRoutes.home,
  });

  final Widget child;
  final bool showBack;
  final bool showBrandHeader;
  final VoidCallback? onBack;
  final String fallbackLocation;

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackLocation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final hasHeader = showBack || showBrandHeader;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cs.surfaceContainerLowest, cs.surface],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (hasHeader)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: showBrandHeader
                      ? _AuthBrandHeader(
                          onBack: () => _handleBack(context),
                        )
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _AuthBackButton(
                            onPressed: () => _handleBack(context),
                          ),
                        ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 480,
                            minHeight: constraints.maxHeight - AppSpacing.md,
                          ),
                          child: child,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthBrandHeader extends StatelessWidget {
  const _AuthBrandHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _AuthBackButton(onPressed: onBack),
        SizedBox(width: AppSpacing.md),
        const BrandMark(size: 36),
        SizedBox(width: AppSpacing.sm),
        const Expanded(
          child: BrandWordmark(
            titleSize: 17,
            alignment: CrossAxisAlignment.start,
          ),
        ),
      ],
    );
  }
}

class _AuthBackButton extends StatelessWidget {
  const _AuthBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: cs.surfaceContainerLowest,
        foregroundColor: cs.onSurface,
        side: BorderSide(color: cs.outlineVariant),
        minimumSize: const Size(44, 44),
      ),
      icon: const Icon(Icons.arrow_back_rounded),
    );
  }
}

class AuthHeroIcon extends StatelessWidget {
  const AuthHeroIcon({
    super.key,
    required this.icon,
    this.color,
    this.backgroundColor,
  });

  final IconData icon;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final foreground = color ?? cs.primary;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: backgroundColor ?? foreground.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, color: foreground, size: 28),
      ),
    );
  }
}
