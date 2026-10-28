import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_page_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_emailController.text.isEmpty) {
      final email = GoRouterState.of(context).uri.queryParameters['email'];
      if (email != null) _emailController.text = email;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(LoginRequested(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ));
  }

  String _withFrom(String path) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    if (from == null || from.isEmpty) return path;
    return Uri(path: path, queryParameters: {'from': from}).toString();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select((AuthBloc bloc) => bloc.state.isLoadingFor(
          AuthOperation.login,
        ));
    final failure = switch (context.watch<AuthBloc>().state) {
      AuthFailure(operation: AuthOperation.login, :final failure) =>
        authFailureMessage(failure, AuthOperation.login),
      _ => null,
    };
    final sessionExpired =
        GoRouterState.of(context).uri.queryParameters['session'] == 'expired';
    final bannerMessage =
        failure ?? (sessionExpired ? 'auth.session_expired'.tr() : null);
    final cs = context.colors;

    return PopScope(
        canPop: false,
        child: AuthPageShell(
          showBrandHeader: true,
          onBack: () => context.go(AppRoutes.candidateWelcome),
          child: BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, next) =>
                next is AuthFailure || next is AuthSuccess,
            listener: (context, state) {
              if (state
                  case AuthFailure(
                    operation: AuthOperation.login,
                    :final failure,
                  )) {
                showGlobalToast(
                  message: authFailureMessage(failure, AuthOperation.login),
                  status: 'error',
                );
              } else if (state
                  case AuthSuccess(
                    operation: AuthOperation.login,
                  )) {
                final from =
                    GoRouterState.of(context).uri.queryParameters['from'];
                if (from != null && from.isNotEmpty) {
                  context.go(from);
                } else {
                  context.go(AppRoutes.home);
                }
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'medical.welcome_back'.tr(),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.6,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'medical.login_subtitle'.tr(),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AuthErrorBanner(message: bannerMessage),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _emailController,
                        label: 'auth.email'.tr(),
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.email_outlined),
                        validator: AuthValidators.email,
                      ),
                      SizedBox(height: AppSpacing.ms),
                      AppTextField(
                        controller: _passwordController,
                        label: 'auth.password'.tr(),
                        enabled: !loading,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        onFieldSubmitted: (_) {
                          if (!loading) _submit();
                        },
                        suffixIcon: IconButton(
                          tooltip: 'medical.toggle_password'.tr(),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                        validator: AuthValidators.loginPassword,
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: loading
                        ? null
                        : () =>
                            context.push(_withFrom(AppRoutes.forgotPassword)),
                    child: Text('auth.forgot_password'.tr()),
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                AppButton(
                  key: const Key('login-submit'),
                  label: 'auth.sign_in'.tr(),
                  onPressed: loading ? null : _submit,
                  isLoading: loading,
                  height: ButtonSize.large,
                  isFullWidth: true,
                ),
                SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: loading
                      ? null
                      : () => context.push(_withFrom(AppRoutes.signup)),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'auth.dont_have_account'.tr(),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        TextSpan(
                          text: 'auth.sign_up'.tr(),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
