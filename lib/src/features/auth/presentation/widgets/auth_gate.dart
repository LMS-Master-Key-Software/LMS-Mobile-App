import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/routing/route_access.dart';
import 'package:cources/src/features/auth/data/repositories/account_state_repository.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import 'package:cources/src/config/delivered_features.dart';

/// Blocks account-only destinations while the session is unknown or absent.
///
/// A signed-in but unverified user is sent to email verification. The original
/// location is preserved so the user returns there after completing the flow.
///
/// A guest session carries no token: it may reach the app shell, but any
/// destination that serves protected content must opt out with
/// [allowGuest] `false`, which sends the visitor to `/auth-required`.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.location,
    required this.child,
    this.checkAccountState = true,
    this.allowGuest = true,
  });

  final String location;
  final Widget child;
  final bool checkAccountState;

  /// Whether a guest — browsing without an account — may see [child].
  ///
  /// Video destinations set this to `false`: playback needs a real token, so
  /// the lecture player is never reachable without signing in.
  final bool allowGuest;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _redirectScheduled = false;
  Future<void>? _accountCheck;
  String? _checkedUserId;
  int _checkGeneration = 0;
  bool _accountApproved = false;
  String? _accountError;

  void _checkAccount(String userId) {
    if (_checkedUserId == userId && _accountCheck != null) return;
    _checkedUserId = userId;
    _accountApproved = false;
    _accountError = null;
    _accountCheck = _loadAccount(++_checkGeneration);
  }

  Future<void> _loadAccount(int generation) async {
    final result = await AccountStateRepository().load();
    if (!mounted || generation != _checkGeneration) return;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      // Terminal account states own the whole screen and offer no retry: a
      // suspended candidate must not sit behind a "try again" button.
      switch (failure) {
        case PasswordChangeRequiredFailure():
          _schedule(AppRoutes.changePassword);
          return;
        case AccountSuspendedFailure():
          await AuthTokenStore.instance.clear();
          if (!mounted) return;
          _schedule(Uri(
            path: AppRoutes.accountSuspended,
            queryParameters: {'reason': failure.message},
          ).toString());
          return;
        case DeviceResetRequiredFailure():
          _schedule(Uri(
            path: AppRoutes.deviceLimit,
            queryParameters: {'reason': failure.message},
          ).toString());
          return;
        default:
          setState(() => _accountError = failure.message);
          return;
      }
    }
    final flags = result.getRight().toNullable()!;
    if (flags.isNewlyRegistered) {
      _schedule(AppRoutes.changePassword);
    } else if (!flags.profileComplete &&
        DeliveredFeatures.profileCompletionBlocks) {
      // The profile update endpoint is not delivered yet, so in real mode an
      // incomplete profile must not trap the candidate.
      _schedule(AppRoutes.completeProfile);
    } else {
      setState(() => _accountApproved = true);
    }
  }

  void _retryAccount() {
    _checkedUserId = null;
    final user = context.read<SessionBloc>().state.userOrNull;
    if (user != null) setState(() => _checkAccount(user.id));
  }

  void _schedule(String location) {
    if (_redirectScheduled) return;
    _redirectScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(location);
      _redirectScheduled = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionBloc, SessionState>(
      listenWhen: (previous, next) =>
          next is SessionUnauthenticated ||
          next is SessionEmailUnverified ||
          next is SessionExpired ||
          (next is SessionGuest && !widget.allowGuest),
      listener: (context, state) => _redirectFor(state),
      builder: (context, state) {
        switch (state) {
          case SessionAuthenticated(:final user):
            if (!widget.checkAccountState ||
                AppConfig.apiRuntime.mode == ApiRuntimeMode.mock) {
              return widget.child;
            }
            _checkAccount(user.id);
            if (_accountApproved) return widget.child;
            if (_accountError != null) {
              return Scaffold(
                body: SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_accountError!),
                        AppButton(
                          label: 'status.retry'.tr(),
                          onPressed: _retryAccount,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return _loading(context, 'auth.checking_session'.tr());
          case SessionGuest():
            if (widget.allowGuest) return widget.child;
            _redirectFor(state);
            return _loading(context, 'auth.sign_in'.tr());
          case SessionUnknown():
            return _loading(context, 'auth.checking_session'.tr());
          case SessionEmailUnverified():
            _redirectFor(state);
            return _loading(context, 'auth.verify_email_title'.tr());
          case SessionUnauthenticated():
            _redirectFor(state);
            return _loading(context, 'auth.sign_in'.tr());
          case SessionExpired():
            _redirectFor(state);
            return _loading(context, 'auth.session_expired'.tr());
        }
      },
    );
  }

  void _redirectFor(SessionState state) {
    switch (state) {
      case SessionAuthenticated():
      case SessionUnknown():
        break;
      case SessionGuest():
        if (widget.allowGuest) break;
        // Guests keep their session: `/auth-required` offers signing in and
        // carries the way back into browsing.
        _schedule(
          RouteAccess.authRequiredUri(widget.location).toString(),
        );
      case SessionEmailUnverified(:final user):
        _schedule(
          RouteAccess.verifyEmailUri(
            user.email,
            returnTo: RouteAccess.requiresAuth(widget.location)
                ? widget.location
                : null,
          ).toString(),
        );
      case SessionUnauthenticated():
        _schedule(RouteAccess.loginUri(widget.location).toString());
      case SessionExpired():
        _schedule(
          RouteAccess.authRequiredUri(widget.location, sessionExpired: true)
              .toString(),
        );
    }
  }

  Widget _loading(BuildContext context, String message) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(child: AppLoading(message: message)),
    );
  }
}
