import 'package:cources/src/imports/imports.dart';

import '../../../learning/presentation/widgets/medical_ui.dart';

String assessmentFailureMessage(Failure failure) {
  final code = failure.code;
  final message = failure.message.trim();
  if (code == ApiErrorCode.reviewNotAvailable) {
    return 'assessment.reviewLocked'.tr();
  }
  // The named codes carry the backend's actionable wording.
  if (failure is AssessmentNotAvailableFailure && message.isEmpty) {
    return 'assessment.notAvailableBody'.tr();
  }
  if (message.isNotEmpty) return message;
  return switch (failure) {
    AssessmentNotAvailableFailure() => 'assessment.notAvailableBody'.tr(),
    ContentNotAvailableFailure() => 'content.unavailableBody'.tr(),
    LevelAccessDeniedFailure() => 'level.accessDeniedBody'.tr(),
    LevelNotAvailableFailure() => 'level.notAvailableBody'.tr(),
    ForbiddenFailure() => 'assessment.accessRestricted'.tr(),
    NotFoundFailure() => 'assessment.notFound'.tr(),
    UnauthorizedFailure() => 'status.session'.tr(),
    TimeoutFailure() || NetworkFailure() => 'assessment.offline'.tr(),
    ConflictFailure() => 'assessment.conflict'.tr(),
    RateLimitFailure() => 'assessment.tooManyAttempts'.tr(),
    _ => 'status.server'.tr(),
  };
}

/// Error presentation for the assessment flow.
///
/// Like `AcademyError`, it first offers the failure to [handleApiFailure] so
/// a suspended account, device conflict, forced password change or expired
/// session reaches its own destination instead of a generic message.
class AssessmentErrorView extends StatefulWidget {
  const AssessmentErrorView({
    super.key,
    required this.failure,
    this.onRetry,
  });

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  State<AssessmentErrorView> createState() => _AssessmentErrorViewState();
}

class _AssessmentErrorViewState extends State<AssessmentErrorView> {
  ApiFailurePresentation _presentation = ApiFailurePresentation.inline;
  Failure? _dispatched;

  @override
  void initState() {
    super.initState();
    _dispatch();
  }

  @override
  void didUpdateWidget(AssessmentErrorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.failure != widget.failure) _dispatch();
  }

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
    if (_presentation == ApiFailurePresentation.navigated) {
      return const AppLoading();
    }
    if (isFullScreenFailure(widget.failure)) {
      return ApiFailureView(failure: widget.failure, onRetry: widget.onRetry);
    }
    final locked = widget.failure is ForbiddenFailure ||
        widget.failure.code == ApiErrorCode.reviewNotAvailable;
    return MedicalEmpty(
      icon: locked ? Icons.lock_outline : Icons.cloud_off_outlined,
      title: locked ? 'assessment.locked'.tr() : 'status.server'.tr(),
      message: assessmentFailureMessage(widget.failure),
      action: widget.onRetry == null
          ? null
          : AppButton(label: 'status.retry'.tr(), onPressed: widget.onRetry),
    );
  }
}
