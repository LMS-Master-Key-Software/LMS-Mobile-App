import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/failure.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

/// State of a voluntary password change (`POST /v1/auth/change-password`).
///
/// Deliberately separate from `InitialPasswordState`: that one drives the
/// forced first-login screen, which no gate may confuse with this one.
sealed class ChangePasswordState {
  const ChangePasswordState();

  bool get isLoading => this is ChangePasswordSubmitting;
}

final class ChangePasswordIdle extends ChangePasswordState {
  const ChangePasswordIdle();
}

final class ChangePasswordSubmitting extends ChangePasswordState {
  const ChangePasswordSubmitting();
}

final class ChangePasswordSucceeded extends ChangePasswordState {
  const ChangePasswordSucceeded(this.user);

  /// The refreshed record, carrying the new `password_changed_at`.
  final AppUser user;
}

final class ChangePasswordFailed extends ChangePasswordState {
  const ChangePasswordFailed(this.failure);

  final Failure failure;

  String? errorFor(String field) => switch (failure) {
        final ValidationFailure validation => validation.errorFor(field),
        _ => null,
      };

  bool get hasFieldErrors => switch (failure) {
        final ValidationFailure validation => validation.fieldErrors.isNotEmpty,
        _ => false,
      };
}

/// The candidate changing their own password from account settings.
///
/// The repository rotates the stored bearer token on success, so nothing here
/// has to sign the candidate out or back in.
class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._repository) : super(const ChangePasswordIdle());

  final AuthRepository _repository;

  Future<bool> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (state.isLoading) return false;

    // Checked here so an obvious typo never costs a round trip, and so the
    // message lands on the field the candidate has to fix.
    if (newPassword != confirmPassword) {
      final message = 'auth.passwords_do_not_match'.tr();
      emit(ChangePasswordFailed(
        ValidationFailure(
          message,
          fieldErrors: {
            'password_confirmation': [message],
          },
        ),
      ));
      return false;
    }

    if (newPassword == currentPassword) {
      final message = 'auth.password_must_differ'.tr();
      emit(ChangePasswordFailed(
        ValidationFailure(
          message,
          fieldErrors: {
            'password': [message],
          },
        ),
      ));
      return false;
    }

    emit(const ChangePasswordSubmitting());
    final result = await _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (isClosed) return false;

    return result.fold(
      (failure) {
        emit(ChangePasswordFailed(failure));
        return false;
      },
      (user) {
        emit(ChangePasswordSucceeded(user));
        return true;
      },
    );
  }

  void reset() {
    if (!state.isLoading) emit(const ChangePasswordIdle());
  }
}
