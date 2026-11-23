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
///
/// Before rendering anything it asks [handleApiFailure] whether the failure
/// owns a destination. A suspended account, a device conflict, a forced
/// password change or an expired session each navigate away instead of being
/// flattened into one generic message here.
class AcademyError extends StatefulWidget {
  const AcademyError({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  State<AcademyError> createState() => _AcademyErrorState();
}

class _AcademyErrorState extends State<AcademyError> {
  ApiFailurePresentation _presentation = ApiFailurePresentation.inline;
  Failure? _dispatched;

  @override
  void initState() {
    super.initState();
    _dispatch();
  }

  @override
  void didUpdateWidget(AcademyError oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.failure != widget.failure) _dispatch();
  }

  /// Navigation cannot happen during build, so it is deferred one frame.
  void _dispatch() {
    if (_dispatched == widget.failure) return;
    _dispatched = widget.failure;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final presentation = handleApiFailure(context, widget.failure);
      if (mounted && presentation != _presentation) {
        setState(() => _presentation = presentation);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Already leaving this screen: do not flash an error on the way out.
    if (_presentation == ApiFailurePresentation.navigated) {
      return const AppLoading();
    }
    if (isFullScreenFailure(widget.failure)) {
      return ApiFailureView(
        failure: widget.failure,
        action: AppButton(
          label: 'mvp.contact_support'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.push(AppRoutes.contactSupport),
        ),
      );
    }
    final copy = apiFailureCopy(widget.failure);
    return MedicalEmpty(
      icon: copy.icon,
      title: copy.title,
      message: copy.message,
      action: widget.onRetry == null
          ? null
          : AppButton(label: 'status.retry'.tr(), onPressed: widget.onRetry!),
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
