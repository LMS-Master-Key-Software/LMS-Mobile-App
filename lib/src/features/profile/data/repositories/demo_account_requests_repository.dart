import 'package:fpdart/fpdart.dart';

import '../../domain/repositories/account_requests_repository.dart';
import '../../../../utils/typedefs.dart';

/// In-memory acknowledgement for development builds only.
class DemoAccountRequestsRepository implements AccountRequestsRepository {
  const DemoAccountRequestsRepository();

  @override
  FutureEither<AccountRequestReceipt> submitSupportRequest(
          String subject, String message) async =>
      right(const AccountRequestReceipt(status: 'demo', isDemo: true));

  @override
  FutureEither<AccountRequestReceipt> requestDeviceReset(String reason) async =>
      right(const AccountRequestReceipt(status: 'demo', isDemo: true));
}
