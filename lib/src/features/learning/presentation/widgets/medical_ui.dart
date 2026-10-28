import 'package:cources/src/imports/imports.dart';

class MedicalScreen extends StatelessWidget {
  const MedicalScreen(
      {super.key,
      required this.title,
      required this.children,
      this.bottom,
      this.showAppBar = true});
  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final bool showAppBar;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: showAppBar ? AppTopBar(title: title) : null,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding =
                  constraints.maxWidth < 600 ? AppSpacing.pagePadding : 32.0;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: ListView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      horizontalPadding,
                      AppSpacing.pagePadding,
                      horizontalPadding,
                      AppSpacing.pagePadding,
                    ),
                    children: [
                      for (final child in children) ...[
                        child,
                        SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: bottom == null
            ? null
            : SafeArea(
                child: Padding(
                    padding: EdgeInsets.all(AppSpacing.pagePadding),
                    child: bottom)),
      );
}

class MedicalPanel extends StatelessWidget {
  const MedicalPanel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
            borderRadius: AppBorders.card, boxShadow: AppShadows.card),
        child: Material(
          color: context.colors.surfaceContainerLowest,
          borderRadius: AppBorders.card,
          child: Padding(
              padding: EdgeInsets.all(AppSpacing.cardPadding), child: child),
        ),
      );
}

class MedicalHeading extends StatelessWidget {
  const MedicalHeading(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style:
          context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700));
}

class MedicalEmpty extends StatelessWidget {
  const MedicalEmpty(
      {super.key,
      required this.icon,
      required this.title,
      required this.message,
      this.action});
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
          child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: AppSpacing.xxxl, color: context.colors.primary),
          SizedBox(height: AppSpacing.lg),
          Text(title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.sm),
          Text(message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant)),
          if (action != null) ...[SizedBox(height: AppSpacing.lg), action!],
        ]),
      ));
}
