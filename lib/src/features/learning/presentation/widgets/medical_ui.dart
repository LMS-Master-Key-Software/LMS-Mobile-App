import 'package:cources/src/imports/imports.dart';

class MedicalScreen extends StatelessWidget {
  const MedicalScreen(
      {super.key,
      required this.title,
      required this.children,
      this.bottom,
      this.showAppBar = true,
      this.onRefresh});
  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final bool showAppBar;
  final Future<void> Function()? onRefresh;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: showAppBar ? AppTopBar(title: title) : null,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: onRefresh ?? () async {},
            notificationPredicate: (_) => onRefresh != null,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding =
                    constraints.maxWidth < 600 ? AppSpacing.pagePadding : 32.0;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: ListView(
                      physics: onRefresh == null
                          ? null
                          : const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsetsDirectional.fromSTEB(
                        horizontalPadding,
                        AppSpacing.pagePadding,
                        horizontalPadding,
                        AppSpacing.pagePadding,
                      ),
                      children: [
                        for (var index = 0;
                            index < children.length;
                            index++) ...[
                          StaggeredEntrance(
                            index: index,
                            child: children[index],
                          ),
                          SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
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

/// Shimmering stand-in that mirrors the card + list-tile rhythm.
class MedicalListSkeleton extends StatelessWidget {
  const MedicalListSkeleton({
    super.key,
    this.items = 4,
    this.showAvatar = true,
  });

  final int items;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        );
    return AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < items; index++) ...[
            MedicalPanel(
              child: Row(
                children: [
                  if (showAvatar) ...[
                    Container(
                      width: AppSpacing.xxxl,
                      height: AppSpacing.xxxl,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: AppBorders.sm,
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(double.infinity, 13),
                        SizedBox(height: AppSpacing.sm),
                        bar(190, 10),
                        SizedBox(height: AppSpacing.xs),
                        bar(120, 9),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

/// Shimmer placeholder for a video surface while playback is authorized.
class MedicalVideoSkeleton extends StatelessWidget {
  const MedicalVideoSkeleton({super.key, this.aspectRatio = 16 / 9});

  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHighest,
            borderRadius: AppBorders.card,
          ),
        ),
      ),
    );
  }
}

class MedicalPanel extends StatelessWidget {
  const MedicalPanel({super.key, required this.child, this.onTap});
  final Widget child;

  /// Makes the whole panel tappable. Interactive children (buttons, list
  /// tiles) still win the gesture, so a card can carry both.
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
            borderRadius: AppBorders.card, boxShadow: AppShadows.card),
        child: Material(
          color: context.colors.surfaceContainerLowest,
          borderRadius: AppBorders.card,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppBorders.card,
            child: Padding(
                padding: EdgeInsets.all(AppSpacing.cardPadding), child: child),
          ),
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
