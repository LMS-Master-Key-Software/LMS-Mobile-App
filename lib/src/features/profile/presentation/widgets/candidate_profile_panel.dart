import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/auth_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/candidate_profile_cubit.dart';

/// Everything `GET /v1/me` returns, bound to one panel.
///
/// Before this existed the profile tab read `CandidateCubit`, which is never
/// populated against the real API (its two endpoints are not served), so the
/// candidate saw "Guest student" and no email. This reads the record the
/// backend actually returns.
///
/// Field coverage: `name`, `email`, `phone`, `status`,
/// `candidate_profile.address`, `.city`, `.country`. The two identifiers
/// (`id`, `candidate_profile.id`) stay out of the UI by design — they are
/// routing keys, not something a candidate reads.
class CandidateProfilePanel extends StatefulWidget {
  const CandidateProfilePanel({super.key});

  @override
  State<CandidateProfilePanel> createState() => _CandidateProfilePanelState();
}

class _CandidateProfilePanelState extends State<CandidateProfilePanel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<CandidateProfileCubit>();
      if (cubit.state.user == null) unawaited(cubit.load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CandidateProfileCubit>();
    final state = cubit.state;
    final user = state.user;

    if (user == null) {
      return switch (state.profile) {
        RequestFailure(:final failure) => MedicalPanel(
            child: ApiFailureView(
              failure: failure,
              action: AppButton(
                label: 'status.retry'.tr(),
                variant: ButtonVariant.outline,
                onPressed: () => unawaited(cubit.load()),
              ),
            ),
          ),
        _ => const MedicalListSkeleton(items: 1),
      };
    }

    final location = user.candidateProfile;
    return MedicalPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: MedicalHeading(user.name)),
              _StatusChip(status: user.accountStatus),
            ],
          ),
          Text(user.email, style: context.textTheme.bodySmall),
          if (user.phone case final phone?)
            _Row(label: 'dental.phone'.tr(), value: phone),
          SizedBox(height: AppSpacing.sm),
          const AppDivider(),
          SizedBox(height: AppSpacing.sm),
          Text(
            'profile.locationLabel'.tr(),
            style: context.textTheme.labelLarge,
          ),
          SizedBox(height: AppSpacing.xs),
          if (location == null || location.isEmpty)
            Text(
              'profile.noLocation'.tr(),
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            )
          else ...[
            if (location.address case final address?)
              _Row(label: 'dental.fieldAddress'.tr(), value: address),
            if (location.city case final city?)
              _Row(label: 'dental.fieldCity'.tr(), value: city),
            if (location.country case final country?)
              _Row(label: 'dental.fieldCountry'.tr(), value: country),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label: ',
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            // Server text of any length must wrap rather than overflow.
            Expanded(
              child: Text(value, style: context.textTheme.bodySmall),
            ),
          ],
        ),
      );
}

/// `status` from `/v1/me`, as a badge rather than raw text.
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AccountStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AccountStatus.active => (
          'profile.statusActive',
          context.appColors.success,
        ),
      AccountStatus.pending => (
          'profile.statusPending',
          context.appColors.warning,
        ),
      AccountStatus.suspended => (
          'profile.statusSuspended',
          context.colors.error,
        ),
      AccountStatus.otherDevice => (
          'profile.statusOtherDevice',
          context.colors.error,
        ),
      AccountStatus.unknown => (
          'profile.statusUnknown',
          context.colors.onSurfaceVariant,
        ),
    };
    return Flexible(
      child: Text(
        label.tr(),
        textAlign: TextAlign.end,
        style: context.textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
