import 'package:cources/src/features/dental/data/repositories/mock_academy_repositories.dart';
import 'package:cources/src/features/dental/data/repositories/pending_academy_repositories.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/mock/mock_api.dart';
import 'package:cources/src/features/dental/presentation/bloc/announcements_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/lecture_ask_cubit.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

/// Announcements are built against an endpoint Laravel has not delivered, so
/// its read must stay an empty success rather than an error.
///
/// Lecture asks *are* delivered (`GET` and `POST /v1/lectures/{lecture}/asks`);
/// those tests pin the paging, the ordering of an accepted ask and the
/// validation the endpoint documents.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('announcements', () {
    test('resolve to an empty success, never an error', () async {
      final cubit = AnnouncementsCubit(const PendingAnnouncementsRepository());
      addTearDown(cubit.close);

      await cubit.load();

      // Empty is a success: the screen shows "no announcements yet", not a
      // failure panel with a retry button.
      expect(cubit.state, isA<RequestSuccess<List<dynamic>>>());
      expect((cubit.state as RequestSuccess).data, isEmpty);
    });
  });

  group('lecture ask', () {
    MockApi api() =>
        MockApi(latency: Duration.zero, slowLatency: Duration.zero);

    test('the first page loads with the server pagination metadata', () async {
      final cubit = LectureAskCubit(MockLectureAskRepository(api()));
      addTearDown(cubit.close);

      await cubit.load('lec_1');

      final asks = cubit.state.asks;
      expect(asks, isA<RequestSuccess<List<LectureQuestionDto>>>());
      expect((asks as RequestSuccess).data, isNotEmpty);
      expect(cubit.state.currentPage, 1);
      expect(cubit.state.total, greaterThan(0));
      // The fixture is one page, so nothing more is offered.
      expect(cubit.state.hasMore, isFalse);
    });

    test('an accepted ask is put at the top without a refetch', () async {
      final cubit = LectureAskCubit(MockLectureAskRepository(api()));
      addTearDown(cubit.close);

      await cubit.load('lec_1');
      final before =
          (cubit.state.asks as RequestSuccess<List<LectureQuestionDto>>)
              .data
              .length;

      final sent = await cubit.submit('lec_1', 'Which landmark is used?');

      expect(sent, isTrue);
      expect(cubit.state.submitFailure, isNull);
      final after =
          (cubit.state.asks as RequestSuccess<List<LectureQuestionDto>>).data;
      expect(after, hasLength(before + 1));
      expect(after.first.body, 'Which landmark is used?');
      expect(cubit.state.total, before + 1);
    });

    test('an empty ask is rejected before any call', () async {
      final cubit = LectureAskCubit(MockLectureAskRepository(api()));
      addTearDown(cubit.close);

      expect(await cubit.submit('lec_1', '   '), isFalse);
      expect(cubit.state.submitFailure, isNull);
    });

    test('a body over 2000 characters is rejected as a validation failure',
        () async {
      final cubit = LectureAskCubit(MockLectureAskRepository(api()));
      addTearDown(cubit.close);

      final sent = await cubit.submit('lec_1', 'x' * 2001);

      expect(sent, isFalse);
      expect(cubit.state.submitFailure, isA<ValidationFailure>());
      expect(
        (cubit.state.submitFailure as ValidationFailure).fieldErrors['body'],
        isNotEmpty,
      );
    });

    test('a rejected read is a failure the screen can retry', () async {
      final cubit = LectureAskCubit(
        MockLectureAskRepository(api(), behavior: MockBehavior.serverError),
      );
      addTearDown(cubit.close);

      await cubit.load('lec_1');

      expect(cubit.state.asks, isA<RequestFailure<List<LectureQuestionDto>>>());
      expect(cubit.state.currentPage, 0);
      expect(cubit.state.hasMore, isFalse);
    });
  });
}
