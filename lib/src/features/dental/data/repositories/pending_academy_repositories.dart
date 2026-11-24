import 'package:fpdart/fpdart.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Repositories for features the client has signed off on in design, but
/// whose endpoints Laravel has not delivered yet.
///
/// They answer with empty content rather than fixtures. Inventing sample
/// announcements would put content in front of a candidate that no
/// administrator ever wrote, so each reader resolves to an empty list and the
/// screen renders its real empty state. Swapping to the API is a one-line
/// change in each method, marked by the TODO.

/// `GET /v1/candidate/announcements`.
class PendingAnnouncementsRepository implements AnnouncementsRepository {
  const PendingAnnouncementsRepository();

  @override
  FutureEither<List<AnnouncementDto>> announcements() async {
    // TODO: Connect to GET /v1/candidate/announcements
    // Replace the empty list with:
    //   _client.request('GET', ApiContract.announcementFeed,
    //       decode: (body) => apiList(body, AnnouncementDto.fromJson));
    return right(const <AnnouncementDto>[]);
  }
}
