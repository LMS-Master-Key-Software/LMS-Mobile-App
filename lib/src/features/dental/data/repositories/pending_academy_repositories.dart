import 'package:fpdart/fpdart.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Repositories for features the client has signed off on in design, but
/// whose endpoints Laravel has not delivered yet.
///
/// They answer with empty content rather than fixtures. Inventing sample
/// announcements or questions would put content in front of a candidate that
/// no administrator ever wrote, so each reader resolves to an empty list and
/// the screen renders its real empty state. Swapping to the API is a one-line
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

/// `GET /v1/lectures/{id}/questions` and `POST /v1/lectures/{id}/questions`.
class PendingLectureAskRepository implements LectureAskRepository {
  const PendingLectureAskRepository();

  @override
  FutureEither<List<LectureQuestionDto>> questions(String lectureId) async {
    // TODO: Connect to GET /v1/lectures/{id}/questions
    // Replace the empty list with:
    //   _client.request('GET', ApiContract.lectureQuestions(lectureId),
    //       decode: (body) => apiList(body, LectureQuestionDto.fromJson));
    return right(const <LectureQuestionDto>[]);
  }

  @override
  FutureEitherVoid submitQuestion(String lectureId, String body) async {
    // TODO: Connect to POST /v1/lectures/{id}/questions
    // Replace this failure with:
    //   _client.request<void>('POST', ApiContract.lectureQuestions(lectureId),
    //       data: {'body': body}, decode: (_) {});
    //
    // Until then the submit must fail loudly: a silent success would tell the
    // candidate their question was sent when nothing left the device.
    return left(const BackendUnavailableFailure(
      'Questions cannot be sent yet. This opens once the API is live.',
    ));
  }
}
