import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/account_setup_cubit.dart';
import 'academy_shared.dart';

/// First login: the admin-issued password must be replaced before anything
/// else opens. Backed by `POST /v1/auth/password`.
class FirstLoginPasswordScreen extends StatefulWidget {
  const FirstLoginPasswordScreen({super.key});

  @override
  State<FirstLoginPasswordScreen> createState() =>
      _FirstLoginPasswordScreenState();
}

class _FirstLoginPasswordScreenState extends State<FirstLoginPasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _localError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AccountSetupCubit>().loadFlags();
    });
  }

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _localError = null);
    if (_next.text != _confirm.text) {
      setState(() => _localError = 'dental.passwordsDoNotMatch'.tr());
      return;
    }
    final saved = await context
        .read<AccountSetupCubit>()
        .changePassword(_current.text, _next.text);
    if (!mounted) return;
    if (saved) {
      context.goNamed('academyProfileSetup');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AccountSetupCubit>().state;
    final failure = switch (state.flags) {
      RequestFailure(:final failure) => failure,
      _ => null,
    };
    return MedicalScreen(
      title: 'dental.changePasswordTitle'.tr(),
      children: [
        const MockModeBanner(),
        Text('dental.changePasswordHint'.tr(),
            style: context.textTheme.bodyMedium),
        SizedBox(height: AppSpacing.lg),
        AppPasswordField(
          controller: _current,
          label: 'dental.currentPassword'.tr(),
        ),
        SizedBox(height: AppSpacing.md),
        AppPasswordField(
          controller: _next,
          label: 'dental.newPassword'.tr(),
        ),
        SizedBox(height: AppSpacing.md),
        AppPasswordField(
          controller: _confirm,
          label: 'dental.confirmPassword'.tr(),
        ),
        if (_localError != null) ...[
          SizedBox(height: AppSpacing.sm),
          Text(_localError!,
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colors.error)),
        ],
        if (failure != null) ...[
          SizedBox(height: AppSpacing.sm),
          Text(failure.message,
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colors.error)),
        ],
        SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'dental.savePassword'.tr(),
          isLoading: state.saving,
          onPressed: state.saving ? null : () => unawaited(_submit()),
        ),
      ],
    );
  }
}

/// Profile completion. `email` is shown read-only: it is server-owned and the
/// update payload never carries it.
class AcademyProfileSetupScreen extends StatefulWidget {
  const AcademyProfileSetupScreen({super.key});

  @override
  State<AcademyProfileSetupScreen> createState() =>
      _AcademyProfileSetupScreenState();
}

class _AcademyProfileSetupScreenState extends State<AcademyProfileSetupScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _country = TextEditingController();
  final _city = TextEditingController();
  final _education = TextEditingController();
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AccountSetupCubit>().loadProfile();
    });
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _address,
      _country,
      _city,
      _education
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _prefill(CandidateProfileDto profile) {
    if (_prefilled) return;
    _prefilled = true;
    _name.text = profile.name;
    _phone.text = profile.phone ?? '';
    _address.text = profile.address ?? '';
    _country.text = profile.country ?? '';
    _city.text = profile.city ?? '';
    _education.text = profile.education ?? '';
  }

  Future<void> _save(CandidateProfileDto profile) async {
    final saved = await context.read<AccountSetupCubit>().saveProfile(
          profile.copyWith(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim(),
            country: _country.text.trim(),
            city: _city.text.trim(),
            education: _education.text.trim(),
          ),
        );
    if (!mounted) return;
    if (saved) context.goNamed('academyLearning');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AccountSetupCubit>();
    final state = cubit.state;
    return MedicalScreen(
      title: 'dental.completeProfileTitle'.tr(),
      children: [
        const MockModeBanner(),
        academyState<CandidateProfileDto>(
          state.profile,
          onRetry: cubit.loadProfile,
          success: (profile) {
            _prefill(profile);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('dental.completeProfileHint'.tr(),
                    style: context.textTheme.bodyMedium),
                SizedBox(height: AppSpacing.lg),
                MedicalPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.email, style: context.textTheme.titleMedium),
                      SizedBox(height: AppSpacing.xs),
                      Text('dental.emailImmutable'.tr(),
                          style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant)),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(controller: _name, label: 'dental.fullName'.tr()),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                    controller: _phone,
                    label: 'dental.phone'.tr(),
                    keyboardType: TextInputType.phone),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                    controller: _country, label: 'dental.fieldCountry'.tr()),
                SizedBox(height: AppSpacing.md),
                AppTextField(controller: _city, label: 'dental.fieldCity'.tr()),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                    controller: _address, label: 'dental.fieldAddress'.tr()),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                    controller: _education, label: 'dental.education'.tr()),
                SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'dental.saveProfile'.tr(),
                  isLoading: state.saving,
                  onPressed:
                      state.saving ? null : () => unawaited(_save(profile)),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
