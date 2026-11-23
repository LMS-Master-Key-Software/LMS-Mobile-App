import 'dart:async';

import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart' show AuthOperation;
import 'package:cources/src/features/auth/presentation/providers/change_password_cubit.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';

/// The candidate changing their own password, from account settings.
///
/// Not to be confused with `ChangePasswordScreen`, which is the **forced**
/// first-login replacement of the admin-issued password: that one targets
/// `POST /v1/auth/initial-password`, cannot be dismissed, and is where every
/// account gate sends a newly registered candidate. This screen targets
/// `POST /v1/auth/change-password`, is reached voluntarily at any time, and
/// can be left without changing anything.
class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    // A failure left over from a previous visit must not greet the candidate.
    context.read<ChangePasswordCubit>().reset();
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final changed = await context.read<ChangePasswordCubit>().submit(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
          confirmPassword: _confirmController.text,
        );
    if (!mounted || !changed) return;
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();
    showGlobalToast(message: 'auth.password_changed'.tr(), status: 'success');
    // The token was rotated in place, so the session continues: going back to
    // settings is the whole outcome. No sign-out, no gate.
    context.pop();
  }

  String? _errorFor(ChangePasswordState state, List<String> fields) {
    if (state is! ChangePasswordFailed) return null;
    for (final field in fields) {
      final message = state.errorFor(field);
      if (message != null) return message;
    }
    return null;
  }

  Widget _visibilityToggle({
    required bool obscured,
    required VoidCallback onToggle,
  }) =>
      IconButton(
        tooltip: 'medical.toggle_password'.tr(),
        onPressed: onToggle,
        icon: Icon(
          obscured
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChangePasswordCubit>().state;
    final loading = state.isLoading;
    final failed = state is ChangePasswordFailed ? state : null;
    final failure = failed?.failure;
    final bannerMessage = failure != null && !(failed?.hasFieldErrors ?? false)
        ? authFailureMessage(failure, AuthOperation.changePassword)
        : null;

    return MedicalScreen(
      title: 'auth.change_password_title'.tr(),
      children: [
        AuthErrorBanner(message: bannerMessage),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                key: const Key('update-password-current'),
                controller: _currentController,
                enabled: !loading,
                label: 'auth.current_password'.tr(),
                obscureText: _obscureCurrent,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: _visibilityToggle(
                  obscured: _obscureCurrent,
                  onToggle: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent),
                ),
                validator: AuthValidators.loginPassword,
                errorText: _errorFor(state, const ['current_password']),
              ),
              SizedBox(height: AppSpacing.ms),
              AppTextField(
                key: const Key('update-password-new'),
                controller: _newController,
                enabled: !loading,
                label: 'auth.new_password'.tr(),
                obscureText: _obscureNew,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: _visibilityToggle(
                  obscured: _obscureNew,
                  onToggle: () => setState(() => _obscureNew = !_obscureNew),
                ),
                validator: AuthValidators.newPassword,
                errorText: _errorFor(state, const ['password', 'new_password']),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                'auth.password_requirements'.tr(),
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              SizedBox(height: AppSpacing.ms),
              AppTextField(
                key: const Key('update-password-confirm'),
                controller: _confirmController,
                enabled: !loading,
                label: 'auth.confirm_new_password'.tr(),
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                onFieldSubmitted: (_) {
                  if (!loading) unawaited(_submit());
                },
                suffixIcon: _visibilityToggle(
                  obscured: _obscureConfirm,
                  onToggle: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                ),
                validator: (value) => AuthValidators.confirmPassword(
                  value,
                  _newController.text,
                ),
                errorText: _errorFor(state, const ['password_confirmation']),
              ),
            ],
          ),
        ),
        AppButton(
          key: const Key('update-password-submit'),
          label: 'auth.change_password_button'.tr(),
          isFullWidth: true,
          height: ButtonSize.large,
          isLoading: loading,
          onPressed: loading ? null : () => unawaited(_submit()),
        ),
        Text(
          'auth.update_password_notice'.tr(),
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
