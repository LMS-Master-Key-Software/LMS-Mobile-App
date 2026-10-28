import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../bloc/candidate_cubit.dart';
import '../../domain/course_entitlement.dart';
import '../../domain/dental_catalog.dart';

class DentalAccessGate extends StatelessWidget {
  const DentalAccessGate(
      {super.key, required this.level, this.courseId, required this.child});
  final int level;
  final String? courseId;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateCubit>().state;
    if (!state.localContentEnabled) {
      return MedicalScreen(title: 'status.maintenance'.tr(), children: [
        MedicalEmpty(
            icon: Icons.cloud_off_outlined,
            title: 'status.maintenance'.tr(),
            message: 'dental.courseApiUnavailable'.tr()),
        AppButton(
            label: 'mvp.contact_support'.tr(),
            onPressed: () => context.pushNamed('contactSupport')),
      ]);
    }
    final module = courseId == null ? null : DentalCatalog.module(courseId!);
    if (state.canBrowseLevel(level) &&
        (courseId == null ||
            (module != null &&
                module.level == level &&
                state.canAccessCourse(module)))) {
      return child;
    }
    final entitlement =
        courseId == null ? null : state.entitlementStatus(courseId!);
    final (title, message) = switch (state.status) {
      VerificationStatus.pending => ('dental.pending', 'dental.pendingHint'),
      VerificationStatus.rejected => ('dental.rejected', 'dental.rejectedHint'),
      VerificationStatus.blocked => ('dental.blocked', 'dental.blockedHint'),
      VerificationStatus.approved when state.level != level => (
          'dental.restrictedLevel',
          'dental.onlyAssignedLevel'
        ),
      VerificationStatus.approved
          when state.device == DeviceStatus.mismatch ||
              state.device == DeviceStatus.resetRequired =>
        ('dental.deviceMismatch', 'dental.deviceMismatchHint'),
      VerificationStatus.approved when courseId != null => switch (
            entitlement) {
          CourseEntitlementStatus.expired => (
              'dental.courseExpired',
              'dental.courseExpiredHint'
            ),
          CourseEntitlementStatus.revoked => (
              'dental.courseRevoked',
              'dental.courseRevokedHint'
            ),
          CourseEntitlementStatus.suspended => (
              'dental.courseSuspended',
              'dental.courseSuspendedHint'
            ),
          _ => ('dental.courseLocked', 'dental.courseLockedHint'),
        },
      VerificationStatus.approved => (
          'dental.accessRestricted',
          'dental.verificationRequired'
        ),
      _ => ('dental.accessRestricted', 'dental.verificationRequired'),
    };
    return MedicalScreen(title: 'dental.accessRestricted'.tr(), children: [
      MedicalEmpty(
          icon: Icons.lock_outline, title: title.tr(), message: message.tr()),
      AppButton(
          label: courseId == null
              ? 'dental.verificationStatus'.tr()
              : 'dental.myLevel'.tr(),
          onPressed: () => context
              .pushNamed(courseId == null ? 'verificationStatus' : 'myLevel')),
      if (courseId != null)
        AppButton(
            label: 'mvp.contact_support'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('contactSupport')),
      if (state.device == DeviceStatus.mismatch ||
          state.device == DeviceStatus.resetRequired)
        AppButton(
            label: 'dental.deviceInfo'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('deviceInfo')),
    ]);
  }
}
