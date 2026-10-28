import '../../../../utils/typedefs.dart';

class AccountRequestReceipt {
  const AccountRequestReceipt({
    required this.status,
    this.requestId,
    this.isDemo = false,
  });

  final String status;
  final String? requestId;
  final bool isDemo;
}

/// Candidate requests; a device reset remains an administrator action.
abstract interface class AccountRequestsRepository {
  FutureEither<AccountRequestReceipt> submitSupportRequest(
      String subject, String message);
  FutureEither<AccountRequestReceipt> requestDeviceReset(String reason);
}
