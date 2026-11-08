import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

/// First-login gate: password change, then profile completion.
class AccountSetupState {
  const AccountSetupState({
    this.flags = const RequestInitial<AccountFlagsDto>(),
    this.profile = const RequestInitial<CandidateProfileDto>(),
    this.saving = false,
  });

  final RequestState<AccountFlagsDto> flags;
  final RequestState<CandidateProfileDto> profile;
  final bool saving;

  /// The candidate must replace the admin-issued password first.
  bool get needsPasswordChange => switch (flags) {
        RequestSuccess(:final data) => data.passwordChangeRequired,
        _ => false,
      };

  /// Then they must complete the profile before the catalog opens.
  bool get needsProfile => switch (flags) {
        RequestSuccess(:final data) =>
          !data.passwordChangeRequired && !data.profileComplete,
        _ => false,
      };

  AccountSetupState copyWith({
    RequestState<AccountFlagsDto>? flags,
    RequestState<CandidateProfileDto>? profile,
    bool? saving,
  }) =>
      AccountSetupState(
        flags: flags ?? this.flags,
        profile: profile ?? this.profile,
        saving: saving ?? this.saving,
      );
}

class AccountSetupCubit extends Cubit<AccountSetupState> {
  AccountSetupCubit(this._repository) : super(const AccountSetupState());

  final AccountRepository _repository;

  Future<void> loadFlags() async {
    emit(state.copyWith(flags: const RequestLoading()));
    final result = await _repository.flags();
    if (isClosed) return;
    emit(state.copyWith(
      flags: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> loadProfile() async {
    emit(state.copyWith(profile: const RequestLoading()));
    final result = await _repository.profile();
    if (isClosed) return;
    emit(state.copyWith(
      profile: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  /// Returns true when the password was accepted.
  Future<bool> changePassword(String current, String next) async {
    emit(state.copyWith(saving: true));
    final result = await _repository.changePassword(
      currentPassword: current,
      newPassword: next,
    );
    if (isClosed) return false;
    emit(state.copyWith(saving: false));
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(flags: RequestFailure(failure)));
      return false;
    }
    await loadFlags();
    return true;
  }

  /// Returns true when the profile was saved.
  Future<bool> saveProfile(CandidateProfileDto profile) async {
    emit(state.copyWith(saving: true));
    final result = await _repository.updateProfile(profile);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(saving: false, profile: RequestFailure(failure)));
        return false;
      },
      (saved) {
        emit(state.copyWith(saving: false, profile: RequestSuccess(saved)));
        return true;
      },
    );
  }
}
