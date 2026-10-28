import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/async_state.dart';
import '../../domain/repositories/account_requests_repository.dart';

class AccountRequestsCubit extends Cubit<RequestState<AccountRequestReceipt>> {
  AccountRequestsCubit({required this.repository, required this.demo})
      : super(const RequestInitial<AccountRequestReceipt>());

  final AccountRequestsRepository repository;
  final bool demo;

  Future<void> submitSupport(String subject, String message) async {
    if (state is RequestLoading<AccountRequestReceipt> ||
        message.trim().isEmpty) {
      return;
    }
    emit(const RequestLoading<AccountRequestReceipt>());
    final result =
        await repository.submitSupportRequest(subject.trim(), message.trim());
    if (isClosed) return;
    result.fold(
      (failure) => emit(RequestFailure<AccountRequestReceipt>(failure)),
      (receipt) => emit(RequestSuccess<AccountRequestReceipt>(receipt)),
    );
  }

  Future<void> requestDeviceReset(String reason) async {
    if (state is RequestLoading<AccountRequestReceipt> ||
        reason.trim().isEmpty) {
      return;
    }
    emit(const RequestLoading<AccountRequestReceipt>());
    final result = await repository.requestDeviceReset(reason.trim());
    if (isClosed) return;
    result.fold(
      (failure) => emit(RequestFailure<AccountRequestReceipt>(failure)),
      (receipt) => emit(RequestSuccess<AccountRequestReceipt>(receipt)),
    );
  }

  void clear() => emit(const RequestInitial<AccountRequestReceipt>());
}
