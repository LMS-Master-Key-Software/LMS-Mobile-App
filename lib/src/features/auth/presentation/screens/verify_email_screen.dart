import 'dart:async';

import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_failure_messages.dart';
import 'package:cources/src/features/auth/presentation/helpers/auth_validators.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/splash/domain/startup_destination.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:cources/src/routing/route_access.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    this.email = '',
    this.token,
    this.returnTo,
  });

  final String email;
  final String? token;
  final String? returnTo;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  Timer? _cooldownTimer;
  int _cooldown = 0;
  bool _refreshInFlight = false;
  bool _awaitingVerifiedSession = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _emailController = TextEditingController(text: widget.email);
    // A browser may already have consumed this deep-link code. Only refresh
    // the current Firebase user; never apply the same code again here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          ((widget.token ?? '').isNotEmpty ||
              context.read<SessionBloc>().state is SessionAuthenticated)) {
        _refresh();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        context.read<SessionBloc>().state.userOrNull != null) {
      _refresh();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_emailController.text.trim().isEmpty) {
      final email = context.read<SessionBloc>().state.userOrNull?.email ?? '';
      if (email.isNotEmpty) _emailController.text = email;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = 60);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  void _refresh() {
    if (_refreshInFlight ||
        _awaitingVerifiedSession ||
        context.read<AuthBloc>().state.isLoading) {
      return;
    }
    _refreshInFlight = true;
    context.read<AuthBloc>().add(const AuthFeedbackCleared());
    context.read<AuthBloc>().add(
          VerifyEmailRequested(
            email: _emailController.text.trim(),
          ),
        );
  }

  void _resend() {
    if (_cooldown > 0 ||
        _awaitingVerifiedSession ||
        context.read<AuthBloc>().state.isLoading ||
        context.read<SessionBloc>().state is! SessionEmailUnverified) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(const AuthFeedbackCleared());
    context.read<AuthBloc>().add(
          ResendVerificationRequested(email: _emailController.text.trim()),
        );
  }

  void _continueAfterVerification(AppUser user) {
    final candidate = context.read<CandidateCubit>().state;
    final destination = resolveStartupDestination(
      session: SessionAuthenticated(user),
      onboardingComplete: true,
      candidate: candidate,
    );
    final next =
        destination is StartupRoute ? destination.location : AppRoutes.home;
    final location = candidate.status == VerificationStatus.approved &&
            RouteAccess.isSafeReturnLocation(widget.returnTo)
        ? widget.returnTo!
        : next;
    context.go(location);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listenWhen: (_, next) =>
          _awaitingVerifiedSession && next is SessionAuthenticated,
      listener: (context, state) {
        if (state case SessionAuthenticated(:final user)) {
          _awaitingVerifiedSession = false;
          _continueAfterVerification(user);
        }
      },
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, next) =>
            next is AuthSuccess || next is AuthFailure,
        listener: (context, state) {
          switch (state) {
            case AuthSuccess(
                operation: AuthOperation.verifyEmail,
                :final user,
                :final message,
              ):
              _refreshInFlight = false;
              showGlobalToast(
                message: message ?? 'auth.email_verified'.tr(),
                status: 'success',
              );
              if (user?.emailVerified ?? false) {
                _awaitingVerifiedSession = true;
                context
                    .read<SessionBloc>()
                    .add(const SessionRefreshRequested());
              }
            case AuthSuccess(
                operation: AuthOperation.resendVerification,
                :final message,
              ):
              _startCooldown();
              showGlobalToast(
                message: message ?? 'auth.verification_sent'.tr(),
                status: 'success',
              );
            case AuthFailure(:final operation, :final failure)
                when operation == AuthOperation.verifyEmail ||
                    operation == AuthOperation.resendVerification:
              if (operation == AuthOperation.resendVerification &&
                  failure is ValidationFailure &&
                  failure.message == 'Email is already verified.') {
                _refresh();
                return;
              }
              if (operation == AuthOperation.verifyEmail) {
                _refreshInFlight = false;
                _awaitingVerifiedSession = false;
              }
              showGlobalToast(
                message: authFailureMessage(failure, operation),
                status: 'error',
              );
            default:
              break;
          }
        },
        child: AuthPageShell(
          showBack: true,
          fallbackLocation: AppRoutes.login,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeroIcon(icon: Icons.mark_email_unread_outlined),
                SizedBox(height: AppSpacing.lg),
                Text(
                  'auth.verify_email_title'.tr(),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'auth.verify_email_subtitle'.tr(),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AuthErrorBanner(
                  message: switch (context.watch<AuthBloc>().state) {
                    AuthFailure(:final operation, :final failure)
                        when operation == AuthOperation.verifyEmail ||
                            operation == AuthOperation.resendVerification =>
                      authFailureMessage(failure, operation),
                    _ => null,
                  },
                ),
                AppTextField(
                  controller: _emailController,
                  readOnly: true,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  label: 'auth.email'.tr(),
                  prefixIcon: const Icon(Icons.email_outlined),
                  validator: AuthValidators.email,
                ),
                SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'auth.verify_email_button'.tr(),
                  isFullWidth: true,
                  height: ButtonSize.large,
                  isLoading: context.select(
                    (AuthBloc bloc) =>
                        bloc.state.isLoadingFor(AuthOperation.verifyEmail),
                  ),
                  onPressed: context.select(
                    (AuthBloc bloc) => bloc.state.isLoading,
                  )
                      ? null
                      : _refresh,
                ),
                SizedBox(height: AppSpacing.xs),
                if (context.watch<SessionBloc>().state
                    is SessionEmailUnverified)
                  TextButton(
                    onPressed: _cooldown > 0 ||
                            _awaitingVerifiedSession ||
                            context
                                .select((AuthBloc bloc) => bloc.state.isLoading)
                        ? null
                        : _resend,
                    child: Text(
                      _cooldown > 0
                          ? '${'auth.resend_in'.tr()} ${_cooldown}s'
                          : 'auth.resend_verification'.tr(),
                    ),
                  ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.login),
                  child: Text('auth.back_to_login'.tr()),
                ),
                if (RouteAccess.isSafeReturnLocation(widget.returnTo))
                  Text(
                    'auth.verify_then_continue'.tr(),
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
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
