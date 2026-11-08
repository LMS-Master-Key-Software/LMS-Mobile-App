import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';

/// Pieces shared by the screens that run against the proposed API.

/// Localized explanation for a server-owned lock.
String lockMessage(LockReason reason) => switch (reason) {
      LockReason.none => '',
      LockReason.notEntitled => 'dental.lockedNotEntitled'.tr(),
      LockReason.levelNotReached => 'dental.lockedLevelNotReached'.tr(),
      LockReason.previousIncomplete => 'dental.lockedPreviousIncomplete'.tr(),
      LockReason.expired => 'dental.lockedExpired'.tr(),
      LockReason.unknown => 'dental.lockedUnknown'.tr(),
    };

/// One consistent error presentation for every academy screen.
class AcademyError extends StatelessWidget {
  const AcademyError({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final locked = failure is ForbiddenFailure;
    return MedicalEmpty(
      icon: locked ? Icons.lock_outline : Icons.cloud_off_outlined,
      title: locked ? 'dental.lockedContent'.tr() : 'status.server'.tr(),
      message: failure.message,
      action: onRetry == null
          ? null
          : AppButton(label: 'status.retry'.tr(), onPressed: onRetry!),
    );
  }
}

/// Renders the four states every academy screen must handle.
Widget academyState<T>(
  RequestState<T> state, {
  required Widget Function(T data) success,
  required VoidCallback onRetry,
  Widget? loading,
}) =>
    switch (state) {
      RequestInitial() ||
      RequestLoading() =>
        loading ?? const MedicalListSkeleton(items: 3),
      RequestFailure(:final failure) =>
        AcademyError(failure: failure, onRetry: onRetry),
      RequestSuccess(:final data) => success(data),
    };

/// Visible reminder that the screen is reading fixtures, not a server.
class MockModeBanner extends StatelessWidget {
  const MockModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode != ApiRuntimeMode.mock) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: AppBorders.card,
      ),
      child: Row(children: [
        Icon(Icons.science_outlined,
            size: 18, color: context.colors.onSecondaryContainer),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'dental.mockModeBanner'.tr(),
            style: context.textTheme.bodySmall
                ?.copyWith(color: context.colors.onSecondaryContainer),
          ),
        ),
      ]),
    );
  }
}

/// Small pill used for moderation and certificate states.
class AcademyBadge extends StatelessWidget {
  const AcademyBadge({super.key, required this.label, this.tone});

  final String label;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final color = tone ?? context.colors.primary;
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppBorders.full,
      ),
      child: Text(label,
          style: context.textTheme.labelSmall?.copyWith(color: color)),
    );
  }
}

/// Lock chip shown on a level, module or lecture row.
class LockChip extends StatelessWidget {
  const LockChip({super.key, required this.reason});

  final LockReason reason;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 16, color: context.colors.outline),
          SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              lockMessage(reason),
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colors.outline),
            ),
          ),
        ],
      );
}
