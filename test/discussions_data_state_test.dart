import 'package:cources/src/features/dental/data/repositories/pending_academy_repositories.dart';
import 'package:cources/src/features/dental/presentation/bloc/announcements_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/lecture_ask_cubit.dart';
import 'package:cources/src/utils/async_state.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

/// Announcements and lecture Q&A are built against endpoints Laravel has not
/// delivered. These tests pin the contract the UI relies on until it does:
/// an empty success for reads, and an honest failure for the write.
void main() {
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
    test('questions resolve to an empty success', () async {
      final cubit = LectureAskCubit(const PendingLectureAskRepository());
      addTearDown(cubit.close);

      await cubit.load('lec_1');

      expect(cubit.state.questions, isA<RequestSuccess<List<dynamic>>>());
      expect((cubit.state.questions as RequestSuccess).data, isEmpty);
    });

    test('submitting a question fails loudly instead of faking a send',
        () async {
      final cubit = LectureAskCubit(const PendingLectureAskRepository());
      addTearDown(cubit.close);

      final sent = await cubit.submit('lec_1', 'Which landmark is used?');

      // A silent success would tell the candidate their question was sent
      // when nothing left the device.
      expect(sent, isFalse);
      expect(cubit.state.submitting, isFalse);
      expect(cubit.state.submitFailure, isA<BackendUnavailableFailure>());
    });

    test('an empty question is rejected before any call', () async {
      final cubit = LectureAskCubit(const PendingLectureAskRepository());
      addTearDown(cubit.close);

      expect(await cubit.submit('lec_1', '   '), isFalse);
      expect(cubit.state.submitFailure, isNull);
    });
  });
}
