import 'package:cources/src/features/profile/domain/repositories/account_requests_repository.dart';
import 'package:cources/src/features/profile/presentation/bloc/account_requests_cubit.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _RequestsRepository implements AccountRequestsRepository {
  String? subject;
  String? message;
  String? resetReason;
  bool fail = false;

  @override
  FutureEither<AccountRequestReceipt> submitSupportRequest(
      String subject, String message) async {
    this.subject = subject;
    this.message = message;
    return fail
        ? left(const ServerFailure('service unavailable'))
        : right(const AccountRequestReceipt(
            status: 'accepted', requestId: 'ticket-1'));
  }

  @override
  FutureEither<AccountRequestReceipt> requestDeviceReset(String reason) async {
    resetReason = reason;
    return fail
        ? left(const ServerFailure('service unavailable'))
        : right(const AccountRequestReceipt(
            status: 'pending', requestId: 'request-1'));
  }
}

void main() {
  test('support request passes trimmed values and reports success', () async {
    final repository = _RequestsRepository();
    final cubit = AccountRequestsCubit(repository: repository, demo: false);
    addTearDown(cubit.close);

    await cubit.submitSupport(' support ', ' Help with my course ');
    expect(repository.subject, 'support');
    expect(repository.message, 'Help with my course');
    expect(cubit.state, isA<RequestSuccess<AccountRequestReceipt>>());
    expect(
        (cubit.state as RequestSuccess<AccountRequestReceipt>).data.requestId,
        'ticket-1');
  });

  test('device reset failure stays a failure; no local reset occurs', () async {
    final repository = _RequestsRepository()..fail = true;
    final cubit = AccountRequestsCubit(repository: repository, demo: false);
    addTearDown(cubit.close);

    await cubit.requestDeviceReset(' New phone ');
    expect(repository.resetReason, 'New phone');
    expect(cubit.state, isA<RequestFailure<AccountRequestReceipt>>());
  });

  test('blank requests never call the repository', () async {
    final repository = _RequestsRepository();
    final cubit = AccountRequestsCubit(repository: repository, demo: true);
    addTearDown(cubit.close);

    await cubit.submitSupport('support', ' ');
    expect(repository.subject, isNull);
    expect(cubit.state, isA<RequestInitial<AccountRequestReceipt>>());
  });
}
