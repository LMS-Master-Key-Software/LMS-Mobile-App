import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';
import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/domain/repositories/auth_repository.dart';

enum AuthOperation {
  login,
  signup,
  forgotPassword,
  resendVerification,
  verifyEmail,
  resetPassword,
  changePassword,
  updateProfile,
}

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthFeedbackCleared extends AuthEvent {
  const AuthFeedbackCleared();
}

final class LoginRequested extends AuthEvent {
  const LoginRequested({required this.email, required this.password});

  final String email;
  final String password;
}

final class SignUpRequested extends AuthEvent {
  const SignUpRequested({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;
}

final class ForgotPasswordRequested extends AuthEvent {
  const ForgotPasswordRequested({required this.email});

  final String email;
}

final class ResendVerificationRequested extends AuthEvent {
  const ResendVerificationRequested({required this.email});

  final String email;
}

final class VerifyEmailRequested extends AuthEvent {
  const VerifyEmailRequested({
    required this.email,
    this.code,
    this.token,
  });

  final String email;
  final String? code;
  final String? token;
}

final class ResetPasswordRequested extends AuthEvent {
  const ResetPasswordRequested({
    required this.email,
    required this.token,
    required this.password,
  });

  final String email;
  final String token;
  final String password;
}

final class ChangePasswordRequested extends AuthEvent {
  const ChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

final class UpdateProfileRequested extends AuthEvent {
  const UpdateProfileRequested({required this.name});

  final String name;
}

sealed class AuthState {
  const AuthState();

  bool get isLoading => this is AuthLoading;

  AuthOperation? get operation => switch (this) {
        AuthLoading(:final operation) => operation,
        AuthSuccess(:final operation) => operation,
        AuthFailure(:final operation) => operation,
        AuthInitial() => null,
      };

  bool isLoadingFor(AuthOperation value) => switch (this) {
        AuthLoading(:final operation) => operation == value,
        _ => false,
      };

  Failure? get failure => switch (this) {
        AuthFailure(:final failure) => failure,
        _ => null,
      };
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading(this.operation);

  @override
  final AuthOperation operation;
}

final class AuthSuccess extends AuthState {
  const AuthSuccess(
    this.operation, {
    this.user,
    this.email,
    this.message,
  });

  @override
  final AuthOperation operation;
  final AppUser? user;
  final String? email;
  final String? message;
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.operation, this.failure);

  @override
  final AuthOperation operation;
  @override
  final Failure failure;
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository repository})
      : _repository = repository,
        super(const AuthInitial()) {
    on<AuthFeedbackCleared>((event, emit) {
      if (!state.isLoading) emit(const AuthInitial());
    });
    on<LoginRequested>(_onLoginRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<ForgotPasswordRequested>(_onForgotPasswordRequested);
    on<ResendVerificationRequested>(_onResendVerificationRequested);
    on<VerifyEmailRequested>(_onVerifyEmailRequested);
    on<ResetPasswordRequested>(_onResetPasswordRequested);
    on<ChangePasswordRequested>(_onChangePasswordRequested);
    on<UpdateProfileRequested>(_onUpdateProfileRequested);
  }

  final AuthRepository _repository;

  bool _busy(Emitter<AuthState> emit, AuthOperation operation) {
    if (state.isLoading) return true;
    emit(AuthLoading(operation));
    return false;
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.login)) return;

    final result =
        await _repository.login(email: event.email, password: event.password);
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.login, failure)),
      (user) => emit(AuthSuccess(AuthOperation.login, user: user)),
    );
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.signup)) return;

    final result = await _repository.signUp(
      name: event.name,
      email: event.email,
      password: event.password,
    );
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.signup, failure)),
      (user) => emit(
        AuthSuccess(
          AuthOperation.signup,
          user: user,
          email: user.email,
          message: 'auth.verification_sent'.tr(),
        ),
      ),
    );
  }

  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.forgotPassword)) return;

    final result = await _repository.forgotPassword(email: event.email);
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.forgotPassword, failure)),
      (_) => emit(
        AuthSuccess(
          AuthOperation.forgotPassword,
          email: event.email,
          message: 'auth.reset_link_sent'.tr(),
        ),
      ),
    );
  }

  Future<void> _onResendVerificationRequested(
    ResendVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.resendVerification)) return;

    final result =
        await _repository.resendVerificationEmail(email: event.email);
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.resendVerification, failure)),
      (_) => emit(
        AuthSuccess(
          AuthOperation.resendVerification,
          email: event.email,
          message: 'auth.verification_sent'.tr(),
        ),
      ),
    );
  }

  Future<void> _onVerifyEmailRequested(
    VerifyEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.verifyEmail)) return;

    final result = await _repository.verifyEmail(
      email: event.email,
      code: event.code,
      token: event.token,
    );
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.verifyEmail, failure)),
      (user) => (user.emailVerified ?? false)
          ? emit(AuthSuccess(
              AuthOperation.verifyEmail,
              user: user,
              email: event.email,
              message: 'auth.email_verified'.tr(),
            ))
          : emit(const AuthFailure(
              AuthOperation.verifyEmail,
              ValidationFailure('Email is not verified yet.'),
            )),
    );
  }

  Future<void> _onResetPasswordRequested(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.resetPassword)) return;

    final result = await _repository.resetPassword(
      email: event.email,
      token: event.token,
      password: event.password,
    );
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.resetPassword, failure)),
      (_) => emit(
        AuthSuccess(
          AuthOperation.resetPassword,
          email: event.email,
          message: 'auth.password_reset_success'.tr(),
        ),
      ),
    );
  }

  Future<void> _onChangePasswordRequested(
    ChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.changePassword)) return;

    final result = await _repository.changePassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.changePassword, failure)),
      (_) => emit(
        AuthSuccess(
          AuthOperation.changePassword,
          message: 'auth.password_changed'.tr(),
        ),
      ),
    );
  }

  Future<void> _onUpdateProfileRequested(
    UpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_busy(emit, AuthOperation.updateProfile)) return;

    final result = await _repository.updateProfile(name: event.name);
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(AuthFailure(AuthOperation.updateProfile, failure)),
      (user) => emit(
        AuthSuccess(
          AuthOperation.updateProfile,
          user: user,
          message: 'auth.profile_updated'.tr(),
        ),
      ),
    );
  }
}
