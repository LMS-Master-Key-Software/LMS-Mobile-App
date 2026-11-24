import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/login_cubit.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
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
    context.read<LoginCubit>().submit(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  /// Enters the app without credentials. Guest mode browses only: the lecture
  /// player refuses it, see `AuthGate.allowGuest`.
  void _continueAsGuest() {
    context.read<SessionBloc>().add(const SessionGuestRequested());
    context.go(AppRoutes.home);
  }

  String _withFrom(String path) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    if (from == null || from.isEmpty) return path;
    return Uri(path: path, queryParameters: {'from': from}).toString();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    final loading = state.isLoading;
    final failed = state is LoginFailed ? state : null;
    final failure = failed?.failure;
    final sessionExpired =
        GoRouterState.of(context).uri.queryParameters['session'] == 'expired';
    final bannerMessage = failure != null && !(failed?.hasFieldErrors ?? false)
        ? authFailureMessage(failure, AuthOperation.login)
        : (sessionExpired ? 'auth.session_expired'.tr() : null);
    final cs = context.colors;

    return PopScope(
      canPop: false,
      child: AuthPageShell(
        showBrandHeader: true,
        onBack: () => context.go(AppRoutes.candidateWelcome),
        child: BlocListener<LoginCubit, LoginState>(
          listenWhen: (previous, next) =>
              next is LoginSucceeded ||
              next is LoginRequiresPasswordChange ||
              next is LoginFailed,
          listener: (context, state) {
            if (state is LoginSucceeded) {
              final from =
                  GoRouterState.of(context).uri.queryParameters['from'];
              context
                  .go(from != null && from.isNotEmpty ? from : AppRoutes.home);
              return;
            }
            // Pending account: the short-lived token is stored, and S009 is
            // the only destination until the initial password is replaced.
            if (state is LoginRequiresPasswordChange) {
              context.go(AppRoutes.changePassword);
              return;
            }
            if (state is LoginFailed) {
              // Suspended, other-device and expired sessions each own a
              // destination. Only what is left becomes a toast.
              final handled = handleApiFailure(context, state.failure);
              if (handled != ApiFailurePresentation.inline) return;
              if (state.hasFieldErrors) return;
              showGlobalToast(
                message: authFailureMessage(
                  state.failure,
                  AuthOperation.login,
                ),
                status: 'error',
              );
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggeredEntrance(
                index: 0,
                child: Text(
                  'medical.welcome_back'.tr(),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              StaggeredEntrance(
                index: 1,
                child: Text(
                  'medical.login_subtitle'.tr(),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              AuthErrorBanner(message: bannerMessage),
              StaggeredEntrance(
                index: 2,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        key: const Key('login-email'),
                        controller: _emailController,
                        label: 'auth.email'.tr(),
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.email_outlined),
                        validator: AuthValidators.email,
                        errorText: failed?.errorFor('email'),
                      ),
                      SizedBox(height: AppSpacing.ms),
                      AppTextField(
                        key: const Key('login-password'),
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
                        errorText: failed?.errorFor('password'),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: StaggeredEntrance(
                  index: 3,
                  child: TextButton(
                    onPressed: loading
                        ? null
                        : () =>
                            context.push(_withFrom(AppRoutes.forgotPassword)),
                    child: Text('auth.forgot_password'.tr()),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              StaggeredEntrance(
                index: 4,
                child: AppButton(
                  key: const Key('login-submit'),
                  label: 'auth.sign_in'.tr(),
                  onPressed: loading ? null : _submit,
                  isLoading: loading,
                  height: ButtonSize.large,
                  isFullWidth: true,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              StaggeredEntrance(
                index: 5,
                child: AppTextButton(
                  key: const Key('login-continue-guest'),
                  label: 'mvp.continue_guest'.tr(),
                  onPressed: loading ? null : _continueAsGuest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
