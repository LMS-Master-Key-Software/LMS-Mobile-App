import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/failure.dart';
import '../../domain/repositories/auth_repository.dart';

sealed class InitialPasswordState {
  const InitialPasswordState();

  bool get isLoading => this is InitialPasswordSubmitting;
}

final class InitialPasswordIdle extends InitialPasswordState {
  const InitialPasswordIdle();
}

final class InitialPasswordSubmitting extends InitialPasswordState {
  const InitialPasswordSubmitting();
}

final class InitialPasswordSucceeded extends InitialPasswordState {
  const InitialPasswordSucceeded();
}

final class InitialPasswordFailed extends InitialPasswordState {
  const InitialPasswordFailed(this.failure);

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

class InitialPasswordCubit extends Cubit<InitialPasswordState> {
  InitialPasswordCubit(this._repository) : super(const InitialPasswordIdle());

  final AuthRepository _repository;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (state.isLoading) return;

    if (newPassword != confirmPassword) {
      final message = 'auth.passwords_do_not_match'.tr();
      emit(InitialPasswordFailed(
        ValidationFailure(
          message,
          fieldErrors: {
            'password_confirmation': [message],
          },
        ),
      ));
      return;
    }

    emit(const InitialPasswordSubmitting());
    final result = await _repository.changeInitialPassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(InitialPasswordFailed(failure)),
      (_) => emit(const InitialPasswordSucceeded()),
    );
  }

  void reset() {
    if (!state.isLoading) emit(const InitialPasswordIdle());
  }
}
