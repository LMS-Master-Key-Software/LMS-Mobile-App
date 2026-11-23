import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/auth_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/profile_repository.dart';

/// The profile record plus the state of an in-flight save.
///
/// They are tracked separately so a failed save keeps the loaded profile on
/// screen instead of replacing it with an error view.
class CandidateProfileState {
  const CandidateProfileState({
    this.profile = const RequestInitial<UserDto>(),
    this.save = const RequestInitial<UserDto>(),
  });

  /// `GET /v1/me`.
  final RequestState<UserDto> profile;

  /// `PATCH /v1/me`.
  final RequestState<UserDto> save;

  UserDto? get user => switch (profile) {
        RequestSuccess(:final data) => data,
        _ => null,
      };

  bool get isSaving => save is RequestLoading<UserDto>;

  CandidateProfileState copyWith({
    RequestState<UserDto>? profile,
    RequestState<UserDto>? save,
  }) =>
      CandidateProfileState(
        profile: profile ?? this.profile,
        save: save ?? this.save,
      );
}

/// Owns the candidate's own `/v1/me` record.
class CandidateProfileCubit extends Cubit<CandidateProfileState> {
  CandidateProfileCubit(this._repository)
      : super(const CandidateProfileState());

  final ProfileRepository _repository;

  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(profile: const RequestLoading<UserDto>()));
    final result = await _repository.profile();
    if (isClosed) return;
    emit(state.copyWith(
      profile: result.fold(RequestFailure<UserDto>.new, RequestSuccess.new),
    ));
  }

  /// Saves the three writable fields and adopts the record the server returns.
  ///
  /// Returns true on success so the screen can pop; the failure stays in
  /// [CandidateProfileState.save] for the error banner.
  Future<bool> saveLocation(UpdateProfileLocationRequest request) async {
    if (isClosed) return false;
    emit(state.copyWith(save: const RequestLoading<UserDto>()));
    final result = await _repository.updateLocation(request);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(save: RequestFailure<UserDto>(failure)));
        return false;
      },
      (user) {
        // The PATCH response is the fresh record: adopt it for both, so no
        // second GET is needed and the screen cannot show a stale location.
        emit(CandidateProfileState(
          profile: RequestSuccess(user),
          save: RequestSuccess(user),
        ));
        return true;
      },
    );
  }

  void clearSaveFailure() {
    if (isClosed || state.save is RequestInitial<UserDto>) return;
    emit(state.copyWith(save: const RequestInitial<UserDto>()));
  }

  void reset() {
    if (isClosed) return;
    emit(const CandidateProfileState());
  }
}
