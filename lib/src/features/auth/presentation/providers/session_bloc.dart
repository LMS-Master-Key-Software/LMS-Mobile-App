import 'dart:async';
import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:cources/src/features/auth/data/guest_mode_preferences.dart';

/// Exhaustive session variants — prefer `switch (state)` over status enums.
sealed class SessionState {
  const SessionState();

  AppUser? get userOrNull => switch (this) {
        SessionAuthenticated(:final user) => user,
        SessionEmailUnverified(:final user) => user,
        _ => null,
      };

  bool get isUnknown => this is SessionUnknown;
  bool get isGuest => this is SessionGuest;
  bool get isAuthenticated => this is SessionAuthenticated;
  bool get isEmailUnverified => this is SessionEmailUnverified;
  bool get isUnauthenticated => this is SessionUnauthenticated;
  bool get isExpired => this is SessionExpired;
}

final class SessionUnknown extends SessionState {
  const SessionUnknown();
}

final class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.user);
  final AppUser user;
}

/// Authenticated, but the backend explicitly reports an unverified email.
final class SessionEmailUnverified extends SessionState {
  const SessionEmailUnverified(this.user);
  final AppUser user;
}

final class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}

/// Browsing without an account.
///
/// There is no token behind this state, so it authorises nothing: it only lets
/// a visitor reach the app shell without an email and password. Destinations
/// that serve protected content — lecture video above all — refuse it, see
/// `AuthGate.allowGuest`.
final class SessionGuest extends SessionState {
  const SessionGuest();
}

/// The server rejected the stored token. The token has already been cleared;
/// this state carries the expiry reason until the user signs in again.
final class SessionExpired extends SessionState {
  const SessionExpired();
}

SessionState sessionFromUser(AppUser? user) => switch (user) {
      null => const SessionUnauthenticated(),
      final AppUser u when u.requiresEmailVerification =>
        SessionEmailUnverified(u),
      final AppUser u => SessionAuthenticated(u),
    };

sealed class SessionEvent {
  const SessionEvent();
}

final class SessionCheckRequested extends SessionEvent {
  const SessionCheckRequested();
}

final class SessionRefreshRequested extends SessionEvent {
  const SessionRefreshRequested();
}

final class SessionUserChanged extends SessionEvent {
  const SessionUserChanged(this.user);
  final AppUser? user;
}

final class SessionLogoutRequested extends SessionEvent {
  const SessionLogoutRequested();
}

/// The visitor chose to browse without signing in.
final class SessionGuestRequested extends SessionEvent {
  const SessionGuestRequested();
}

final class SessionExpiredDetected extends SessionEvent {
  const SessionExpiredDetected();
}

class SessionBloc extends Bloc<SessionEvent, SessionState>
    with StreamSubscriptionsMixin {
  SessionBloc({
    required AuthRepository repository,
    Stream<void>? expiryEvents,
    GuestModePreferences? guestMode,
  })  : _repository = repository,
        _expiryEvents = expiryEvents ?? SessionExpiryService.instance.expired,
        _guestMode = guestMode ?? GuestModePreferences(),
        super(const SessionUnknown()) {
    on<SessionCheckRequested>(_onCheckRequested);
    on<SessionRefreshRequested>(_onRefreshRequested);
    on<SessionUserChanged>(_onUserChanged);
    on<SessionLogoutRequested>(_onLogoutRequested);
    on<SessionGuestRequested>(_onGuestRequested);
    on<SessionExpiredDetected>(_onExpiredDetected);
    add(const SessionCheckRequested());
  }

  final AuthRepository _repository;
  final Stream<void> _expiryEvents;
  final GuestModePreferences _guestMode;

  /// Mirrors the stored guest choice so the signed-out state can be resolved
  /// synchronously by the handlers below.
  bool _guestActive = false;

  /// Signed out, with the guest choice taken into account.
  SessionState get _signedOutState =>
      _guestActive ? const SessionGuest() : const SessionUnauthenticated();

  Future<void> _onCheckRequested(
    SessionCheckRequested event,
    Emitter<SessionState> emit,
  ) async {
    await cancelSubscriptions();
    addSubscription(
      _expiryEvents.listen((_) {
        add(const SessionExpiredDetected());
      }),
    );
    addSubscription(
      _repository.onAuthStateChanged.listen((user) {
        add(SessionUserChanged(user));
      }),
    );

    // Read before the session is resolved: the signed-out state is either
    // guest browsing or the sign-in screen, and launch must not flicker
    // between the two.
    _guestActive = await _guestMode.isActive();
    final result = await _repository.checkAuthState();
    if (emit.isDone || state is SessionExpired) return;
    emit(result.fold(
      (_) => _signedOutState,
      (user) => user == null ? _signedOutState : sessionFromUser(user),
    ));
  }

  Future<void> _onRefreshRequested(
    SessionRefreshRequested event,
    Emitter<SessionState> emit,
  ) async {
    final result = await _repository.checkAuthState();
    if (emit.isDone || state is SessionExpired) return;
    emit(result.fold(
      (_) => _signedOutState,
      (user) => user == null ? _signedOutState : sessionFromUser(user),
    ));
  }

  void _onUserChanged(
    SessionUserChanged event,
    Emitter<SessionState> emit,
  ) {
    if (event.user == null && state is SessionExpired) return;
    final user = event.user;
    emit(user == null ? _signedOutState : sessionFromUser(user));
  }

  void _onExpiredDetected(
    SessionExpiredDetected event,
    Emitter<SessionState> emit,
  ) {
    if (state is SessionExpired) return;
    emit(const SessionExpired());
  }

  Future<void> _onLogoutRequested(
    SessionLogoutRequested event,
    Emitter<SessionState> emit,
  ) async {
    // Signing out of a guest session must also drop the guest choice,
    // otherwise the next launch would walk straight back into the app shell.
    _guestActive = false;
    await _guestMode.clear();
    await _repository.logout();
    emit(const SessionUnauthenticated());
  }

  Future<void> _onGuestRequested(
    SessionGuestRequested event,
    Emitter<SessionState> emit,
  ) async {
    _guestActive = true;
    await _guestMode.activate();
    // A real session always wins: the choice is remembered, but it must not
    // demote a signed-in candidate.
    if (emit.isDone || state.userOrNull != null) return;
    emit(const SessionGuest());
  }

  @override
  Future<void> close() async {
    await cancelSubscriptions();
    return super.close();
  }
}
