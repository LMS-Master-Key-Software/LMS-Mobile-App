import 'package:fpdart/fpdart.dart';

import '../../domain/repositories/account_requests_repository.dart';
import '../../../../services/api/candidate_api_gateway.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';

class ApiAccountRequestsRepository implements AccountRequestsRepository {
  const ApiAccountRequestsRepository(this.gateway);

  final CandidateApiGateway gateway;

  @override
  FutureEither<AccountRequestReceipt> submitSupportRequest(
      String subject, String message) async {
    final result = await gateway.supportRequest(subject, message);
    return result.flatMap((data) {
      final id = data['ticket_id'];
      final status = data['status'];
      if (id is! String || id.isEmpty || status is! String || status.isEmpty) {
        return left(const ServerFailure('Invalid support receipt response.'));
      }
      return right(AccountRequestReceipt(status: status, requestId: id));
    });
  }

  @override
  FutureEither<AccountRequestReceipt> requestDeviceReset(String reason) async {
    final result = await gateway.requestDeviceReset(reason);
    return result.flatMap((data) {
      final id = data['request_id'];
      final status = data['status'];
      if (id is! String || id.isEmpty || status is! String || status.isEmpty) {
        return left(
            const ServerFailure('Invalid device reset receipt response.'));
      }
      return right(AccountRequestReceipt(status: status, requestId: id));
    });
  }
}
