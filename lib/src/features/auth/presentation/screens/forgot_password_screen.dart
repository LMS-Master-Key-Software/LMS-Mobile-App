import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';

import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_page_shell.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          ForgotPasswordRequested(email: _emailController.text.trim()),
        );
  }

  String get _loginLocation {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return Uri(
      path: AppRoutes.login,
      queryParameters: {
        if (_emailController.text.trim().isNotEmpty)
          'email': _emailController.text.trim(),
        if (from != null && from.isNotEmpty) 'from': from,
      },
    ).toString();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final loading = authState.isLoadingFor(AuthOperation.forgotPassword);
    final sent = authState is AuthSuccess &&
        authState.operation == AuthOperation.forgotPassword;
    final failure = switch (authState) {
      AuthFailure(operation: AuthOperation.forgotPassword, :final failure) =>
        authFailureMessage(failure, AuthOperation.forgotPassword),
      _ => null,
    };

    return AuthPageShell(
      showBack: true,
      fallbackLocation: _loginLocation,
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, next) => next is AuthSuccess,
        listener: (context, state) {
          if (state
              case AuthSuccess(
                operation: AuthOperation.forgotPassword,
                :final message,
              )) {
            showGlobalToast(
              message: message ?? 'auth.reset_link_sent'.tr(),
              status: 'success',
            );
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeroIcon(
              icon: sent
                  ? Icons.mark_email_read_outlined
                  : Icons.lock_reset_outlined,
              color: sent ? context.appColors.success : null,
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              sent
                  ? 'auth.check_email'.tr()
                  : 'auth.forgot_password_title'.tr(),
              style: context.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.12,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              sent
                  ? 'auth.reset_link_sent_body'.tr()
                  : 'auth.forgot_password_subtitle'.tr(),
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (sent) ...[
              SizedBox(height: AppSpacing.md),
              Container(
                padding: EdgeInsets.all(AppSpacing.ms),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHigh,
                  borderRadius: AppBorders.md,
                  border: Border.all(color: context.colors.outlineVariant),
                ),
                child: Text(
                  _emailController.text.trim(),
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            SizedBox(height: AppSpacing.xl),
            if (!sent) ...[
              AuthErrorBanner(message: failure),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _emailController,
                      enabled: !loading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      label: 'auth.email'.tr(),
                      prefixIcon: const Icon(Icons.email_outlined),
                      onFieldSubmitted: (_) {
                        if (!loading) _submit();
                      },
                      validator: AuthValidators.email,
                    ),
                    SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'auth.send_reset_link'.tr(),
                      isLoading: loading,
                      onPressed: loading ? null : _submit,
                      height: ButtonSize.large,
                      isFullWidth: true,
                    ),
                  ],
                ),
              ),
            ] else ...[
              AppButton(
                label: 'auth.back_to_login'.tr(),
                height: ButtonSize.large,
                isFullWidth: true,
                onPressed: () => context.go(_loginLocation),
              ),
              SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'auth.resend_reset_link'.tr(),
                variant: ButtonVariant.ghost,
                isFullWidth: true,
                onPressed: _emailController.text.trim().isEmpty
                    ? null
                    : () => context.read<AuthBloc>().add(
                          ForgotPasswordRequested(
                            email: _emailController.text.trim(),
                          ),
                        ),
              ),
            ],
            SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: () => context.go(_loginLocation),
              child: Text('auth.back_to_login'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
