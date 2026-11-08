import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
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
    context.read<AuthBloc>().add(
          ChangePasswordRequested(
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select((AuthBloc bloc) =>
        bloc.state.isLoadingFor(AuthOperation.changePassword));
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, next) =>
          next is AuthSuccess || next is AuthFailure,
      listener: (context, state) {
        switch (state) {
          case AuthSuccess(
              operation: AuthOperation.changePassword,
              :final message,
            ):
            _currentController.clear();
            _newController.clear();
            _confirmController.clear();
            showGlobalToast(
              message: message ?? 'auth.password_changed'.tr(),
              status: 'success',
            );
            context.go(AppRoutes.home);
          case AuthFailure(
              operation: AuthOperation.changePassword,
              :final failure,
            ):
            showGlobalToast(
              message:
                  authFailureMessage(failure, AuthOperation.changePassword),
              status: 'error',
            );
          default:
            break;
        }
      },
      child: AuthPageShell(
        showBack: true,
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
              AuthErrorBanner(
                message: switch (context.watch<AuthBloc>().state) {
                  AuthFailure(
                    operation: AuthOperation.changePassword,
                    :final failure,
                  ) =>
                    authFailureMessage(failure, AuthOperation.changePassword),
                  _ => null,
                },
              ),
              AppTextField(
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
              ),
              SizedBox(height: AppSpacing.ms),
              AppTextField(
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
              ),
              SizedBox(height: AppSpacing.lg),
              AppButton(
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
    );
  }
}
