import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/routing/route_access.dart';

/// Blocks account-only destinations while the session is unknown or absent.
///
/// A signed-in but unverified user is sent to email verification. The original
/// location is preserved so the user returns there after completing the flow.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _redirectScheduled = false;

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
          next is SessionExpired,
      listener: (context, state) => _redirectFor(state),
      builder: (context, state) {
        switch (state) {
          case SessionAuthenticated():
            return widget.child;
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
          RouteAccess.loginUri(widget.location, sessionExpired: true)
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
