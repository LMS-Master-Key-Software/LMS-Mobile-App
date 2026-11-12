import 'package:cources/src/imports/imports.dart';

import '../../../learning/presentation/widgets/medical_ui.dart';

String assessmentFailureMessage(Failure failure) {
  final code = failure.code;
  final message = failure.message.trim();
  if (code == 'REVIEW_NOT_AVAILABLE') return 'assessment.reviewLocked'.tr();
  if (message.isNotEmpty) return message;
  return switch (failure) {
    ForbiddenFailure() => 'assessment.accessRestricted'.tr(),
    NotFoundFailure() => 'assessment.notFound'.tr(),
    UnauthorizedFailure() => 'status.session'.tr(),
    TimeoutFailure() || NetworkFailure() => 'assessment.offline'.tr(),
    ConflictFailure() => 'assessment.conflict'.tr(),
    RateLimitFailure() => 'assessment.tooManyAttempts'.tr(),
    _ => 'status.server'.tr(),
  };
}

class AssessmentErrorView extends StatelessWidget {
  const AssessmentErrorView({
    super.key,
    required this.failure,
    this.onRetry,
  });

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final locked =
        failure is ForbiddenFailure || failure.code == 'REVIEW_NOT_AVAILABLE';
    return MedicalEmpty(
      icon: locked ? Icons.lock_outline : Icons.cloud_off_outlined,
      title: locked ? 'assessment.locked'.tr() : 'status.server'.tr(),
      message: assessmentFailureMessage(failure),
      action: onRetry == null
          ? null
          : AppButton(label: 'status.retry'.tr(), onPressed: onRetry),
    );
  }
}
