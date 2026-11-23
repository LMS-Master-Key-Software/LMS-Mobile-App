import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/initial_password_cubit.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_page_shell.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<InitialPasswordCubit>().submit(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
          confirmPassword: _confirmController.text,
        );
  }

  String? _errorFor(InitialPasswordState state, List<String> fields) {
    if (state is! InitialPasswordFailed) return null;
    for (final field in fields) {
      final message = state.errorFor(field);
      if (message != null) return message;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InitialPasswordCubit>().state;
    final loading = state.isLoading;
    final failed = state is InitialPasswordFailed ? state : null;
    final failure = failed?.failure;
    final bannerMessage = failure != null && !(failed?.hasFieldErrors ?? false)
        ? authFailureMessage(failure, AuthOperation.changePassword)
        : null;
    final passwordChangedMessage = 'auth.password_changed'.tr();

    return BlocListener<InitialPasswordCubit, InitialPasswordState>(
      listenWhen: (previous, next) =>
          next is InitialPasswordSucceeded || next is InitialPasswordFailed,
      listener: (context, state) {
        if (state is InitialPasswordSucceeded) {
          _currentController.clear();
          _newController.clear();
          _confirmController.clear();
          showGlobalToast(
            message: passwordChangedMessage,
            status: 'success',
          );
          context.go(AppRoutes.home);
          return;
        }
        if (state is InitialPasswordFailed && !state.hasFieldErrors) {
          showGlobalToast(
            message: authFailureMessage(
              state.failure,
              AuthOperation.changePassword,
            ),
            status: 'error',
          );
        }
      },
      // S009 is forced: a pending account cannot navigate away before the
      // initial password is replaced.
      child: PopScope(
        canPop: false,
        child: AuthPageShell(
          showBack: false,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeroIcon(icon: Icons.lock_reset_rounded),
                SizedBox(height: AppSpacing.lg),
                Text(
                  'auth.change_password_title'.tr(),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'auth.change_password_subtitle'.tr(),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AuthErrorBanner(message: bannerMessage),
                AppTextField(
                  key: const Key('initial-password-current'),
                  controller: _currentController,
                  enabled: !loading,
                  label: 'auth.current_password'.tr(),
                  obscureText: _obscureCurrent,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'medical.toggle_password'.tr(),
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                    icon: Icon(
                      _obscureCurrent
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  validator: AuthValidators.loginPassword,
                  errorText: _errorFor(state, const ['current_password']),
                ),
                SizedBox(height: AppSpacing.ms),
                AppTextField(
                  key: const Key('initial-password-new'),
                  controller: _newController,
                  enabled: !loading,
                  label: 'auth.new_password'.tr(),
                  obscureText: _obscureNew,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'medical.toggle_password'.tr(),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  validator: AuthValidators.newPassword,
                  errorText:
                      _errorFor(state, const ['password', 'new_password']),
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
                  key: const Key('initial-password-confirm'),
                  controller: _confirmController,
                  enabled: !loading,
                  label: 'auth.confirm_new_password'.tr(),
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  onFieldSubmitted: (_) {
                    if (!loading) _submit();
                  },
                  suffixIcon: IconButton(
                    tooltip: 'medical.toggle_password'.tr(),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                  validator: (value) => AuthValidators.confirmPassword(
                    value,
                    _newController.text,
                  ),
                  errorText: _errorFor(state, const ['password_confirmation']),
                ),
                SizedBox(height: AppSpacing.lg),
                AppButton(
                  key: const Key('initial-password-submit'),
                  label: 'auth.change_password_button'.tr(),
                  isFullWidth: true,
                  height: ButtonSize.large,
                  isLoading: loading,
                  onPressed: loading ? null : _submit,
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  'auth.change_password_notice'.tr(),
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
