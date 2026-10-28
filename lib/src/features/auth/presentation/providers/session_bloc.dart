import 'dart:async';
import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

/// Exhaustive session variants — prefer `switch (state)` over status enums.
sealed class SessionState {
  const SessionState();

  AppUser? get userOrNull => switch (this) {
        SessionAuthenticated(:final user) => user,
        SessionEmailUnverified(:final user) => user,
        _ => null,
      };

  bool get isUnknown => this is SessionUnknown;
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

final class SessionExpiredDetected extends SessionEvent {
  const SessionExpiredDetected();
}

class SessionBloc extends Bloc<SessionEvent, SessionState>
    with StreamSubscriptionsMixin {
  SessionBloc({
    required AuthRepository repository,
    Stream<void>? expiryEvents,
  })  : _repository = repository,
        _expiryEvents = expiryEvents ?? SessionExpiryService.instance.expired,
        super(const SessionUnknown()) {
    on<SessionCheckRequested>(_onCheckRequested);
    on<SessionRefreshRequested>(_onRefreshRequested);
    on<SessionUserChanged>(_onUserChanged);
    on<SessionLogoutRequested>(_onLogoutRequested);
    on<SessionExpiredDetected>(_onExpiredDetected);
    add(const SessionCheckRequested());
  }

  final AuthRepository _repository;
  final Stream<void> _expiryEvents;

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

    final result = await _repository.checkAuthState();
    if (emit.isDone || state is SessionExpired) return;
    emit(result.fold(
      (_) => const SessionUnauthenticated(),
      sessionFromUser,
    ));
  }

  Future<void> _onRefreshRequested(
    SessionRefreshRequested event,
    Emitter<SessionState> emit,
  ) async {
    final result = await _repository.checkAuthState();
    if (emit.isDone || state is SessionExpired) return;
    emit(result.fold(
      (_) => const SessionUnauthenticated(),
      sessionFromUser,
    ));
  }

  void _onUserChanged(
    SessionUserChanged event,
    Emitter<SessionState> emit,
  ) {
    if (event.user == null && state is SessionExpired) return;
    emit(sessionFromUser(event.user));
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
    await _repository.logout();
    emit(const SessionUnauthenticated());
  }

  @override
  Future<void> close() async {
    await cancelSubscriptions();
    return super.close();
  }
}
