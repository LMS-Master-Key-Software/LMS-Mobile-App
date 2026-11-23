import '../../../../../imports/core_imports.dart';

/// Full-screen presentation for a failure the backend named explicitly.
///
/// `LEVEL_ACCESS_DENIED`, `CONTENT_NOT_AVAILABLE` and
/// `ASSESSMENT_NOT_AVAILABLE` each take over the screen instead of appearing
/// as a small inline error, because none of them is retryable by the
/// candidate on the current screen.
///
/// The copy comes from [apiFailureCopy], which prefers the server's own
/// message over any local fallback.
class ApiFailureView extends StatelessWidget {
  const ApiFailureView({
    super.key,
    required this.failure,
    this.onRetry,
    this.action,
  });

  final Failure failure;
  final VoidCallback? onRetry;

  /// Extra action rendered under the retry button (for example "Contact
  /// support" on an access-denied screen).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final copy = apiFailureCopy(failure);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              copy.icon,
              size: AppSpacing.xxxl,
              color: context.colors.primary,
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              copy.title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              copy.message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const Key('api-failure-retry'),
                label: 'status.retry'.tr(),
                variant: ButtonVariant.outline,
                onPressed: onRetry,
              ),
            ],
            if (action != null) ...[
              SizedBox(height: AppSpacing.sm),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
