import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:cources/src/routing/route_access.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.email = '',
    this.token = '',
    this.returnTo,
  });

  final String email;
  final String token;
  final String? returnTo;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  bool get _hasValidLink =>
      widget.token.trim().isNotEmpty &&
      AuthValidators.email(widget.email) == null;

  String _loginLocation({bool resetComplete = false}) {
    return Uri(
      path: AppRoutes.login,
      queryParameters: {
        if (widget.email.isNotEmpty) 'email': widget.email,
        if (resetComplete) 'reset': '1',
        if (RouteAccess.isSafeReturnLocation(widget.returnTo))
          'from': widget.returnTo!,
      },
    ).toString();
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          ResetPasswordRequested(
            email: _emailController.text.trim(),
            token: widget.token.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select((AuthBloc bloc) =>
        bloc.state.isLoadingFor(AuthOperation.resetPassword));
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, next) =>
          next is AuthSuccess || next is AuthFailure,
      listener: (context, state) {
        switch (state) {
          case AuthSuccess(
              operation: AuthOperation.resetPassword,
              :final message,
            ):
            showGlobalToast(
              message: message ?? 'auth.password_reset_success'.tr(),
              status: 'success',
            );
            context.go(_loginLocation(resetComplete: true));
          case AuthFailure(
              operation: AuthOperation.resetPassword,
              :final failure,
            ):
            showGlobalToast(
              message: authFailureMessage(failure, AuthOperation.resetPassword),
              status: 'error',
            );
          default:
            break;
        }
      },
      child: AuthPageShell(
        showBack: true,
        fallbackLocation: _loginLocation(),
        child: _hasValidLink ? _buildForm(context, loading) : _buildInvalid(),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool loading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeroIcon(icon: Icons.password_rounded),
          SizedBox(height: AppSpacing.lg),
          Text(
            'auth.reset_password_title'.tr(),
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'auth.reset_password_subtitle'.tr(),
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          AuthErrorBanner(
            message: switch (context.watch<AuthBloc>().state) {
              AuthFailure(
                operation: AuthOperation.resetPassword,
                :final failure,
              ) =>
                authFailureMessage(failure, AuthOperation.resetPassword),
              _ => null,
            },
          ),
          AppTextField(
            controller: _passwordController,
            enabled: !loading,
            label: 'auth.new_password'.tr(),
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              tooltip: 'medical.toggle_password'.tr(),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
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
            label: 'auth.confirm_password'.tr(),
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
              _passwordController.text,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'auth.reset_password_button'.tr(),
            isFullWidth: true,
            height: ButtonSize.large,
            isLoading: loading,
            onPressed: loading ? null : _submit,
          ),
          SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => context.go(_loginLocation()),
            child: Text('auth.back_to_login'.tr()),
          ),
        ],
      ),
    );
  }

  Widget _buildInvalid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeroIcon(
          icon: Icons.link_off_rounded,
          color: context.colors.error,
        ),
        SizedBox(height: AppSpacing.lg),
        Text(
          'auth.invalid_reset_link'.tr(),
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          'auth.invalid_reset_link_body'.tr(),
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'auth.request_new_link'.tr(),
          height: ButtonSize.large,
          isFullWidth: true,
          onPressed: () => context.go(
            Uri(
              path: AppRoutes.forgotPassword,
              queryParameters: {
                if (RouteAccess.isSafeReturnLocation(widget.returnTo))
                  'from': widget.returnTo!,
              },
            ).toString(),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: () => context.go(_loginLocation()),
          child: Text('auth.back_to_login'.tr()),
        ),
      ],
    );
  }
}
