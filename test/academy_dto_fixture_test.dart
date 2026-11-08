import 'dart:convert';
import 'dart:io';

import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

/// Parses every mock fixture with the DTO that the real API response will be
/// parsed with. A fixture that drifts from the contract fails here.
Object? _fixture(String name) =>
    jsonDecode(File('assets/mock_api/$name.json').readAsStringSync());

void main() {
  group('fixtures match the DTO contract', () {
    test('account flags', () {
      final dto = AccountFlagsDto.fromJson(apiData(_fixture('account_flags')));
      expect(dto.isNewlyRegistered, isTrue);
      expect(dto.passwordChangeRequired, isTrue);
      expect(dto.profileComplete, isFalse);
      expect(dto.passwordChangedAt, isNull);
    });

    test('profile keeps nullable address fields and an immutable email', () {
      final dto = CandidateProfileDto.fromJson(apiData(_fixture('profile')));
      expect(dto.email, 'kareem@example.com');
      expect(dto.address, isNull);
      expect(dto.country, isNull);
      expect(dto.city, isNull);
      expect(dto.toUpdateJson().containsKey('email'), isFalse);
    });

    test('learning tree carries server-owned lock state', () {
      final root = apiObject(_fixture('learning'));
      final levels = (root['data']! as List).map(LevelDto.fromJson).toList();
      expect(levels, hasLength(2));

      final level1 = levels.first;
      expect(level1.locked, isFalse);
      expect(level1.modules, hasLength(2));
      expect(level1.hasFinalExam, isTrue);

      final lockedLecture = level1.modules[1].lectures[1];
      expect(lockedLecture.locked, isTrue);
      expect(lockedLecture.lockReason, LockReason.previousIncomplete);

      final level2 = levels[1];
      expect(level2.locked, isTrue);
      expect(level2.lockReason, LockReason.levelNotReached);
      expect(level2.modules, isEmpty);
    });

    test('attachments and the signed view URL', () {
      final page =
          ApiPage.parse(_fixture('attachments'), LectureAttachmentDto.fromJson);
      expect(page.items, hasLength(2));
      expect(page.items.first.isPdf, isTrue);
      expect(page.items.first.downloadable, isFalse);

      final url = AttachmentViewUrlDto.fromJson(
          apiData(_fixture('attachment_view_url')));
      expect(url.url.scheme, 'https');
      expect(url.expiresAt.isAfter(DateTime.now()), isTrue);
    });

    test('comments nest replies and keep moderation state', () {
      final page = ApiPage.parse(_fixture('comments'), CommentDto.fromJson);
      expect(page.items, hasLength(2));
      expect(page.items.first.replies, hasLength(1));
      expect(page.items.first.replies.first.isInstructor, isTrue);
      expect(page.items[1].moderationStatus, ModerationStatus.pending);
      expect(page.items[1].isMine, isTrue);
    });

    test('discussions list and detail', () {
      final page =
          ApiPage.parse(_fixture('discussions'), DiscussionThreadDto.fromJson);
      expect(page.items, hasLength(2));
      expect(page.items[1].resolved, isTrue);

      final detail =
          DiscussionThreadDto.fromJson(apiData(_fixture('discussion_detail')));
      expect(detail.replies, hasLength(2));
      expect(detail.replies.last.isInstructor, isTrue);
    });

    test('assessment eligibility, questions and result', () {
      final eligibility = AssessmentEligibilityDto.fromJson(
          apiData(_fixture('assessment_eligibility')));
      expect(eligibility.eligible, isTrue);
      expect(eligibility.attemptsUsed, 1);
      expect(eligibility.attemptsAllowed, 3);
      expect(eligibility.hasAttemptsLeft, isTrue);
      expect(eligibility.lastResult?.passed, isFalse);

      final questions =
          (apiObject(_fixture('assessment_questions'))['data']! as List)
              .map(AssessmentQuestionDto.fromJson)
              .toList();
      expect(questions, hasLength(2));
      // The quiz screen keys answers on the option id.
      expect(questions.first.options.every((o) => o.id.isNotEmpty), isTrue);

      final result =
          AssessmentResultDto.fromJson(apiData(_fixture('assessment_result')));
      expect(result.passed, isTrue);
      expect(result.answers, hasLength(2));
      expect(result.certificateId, 'cert_lvl_1');
    });

    test('certificates cover every status', () {
      final page =
          ApiPage.parse(_fixture('certificates'), CertificateDto.fromJson);
      expect(page.items.map((c) => c.status), [
        CertificateStatus.issued,
        CertificateStatus.pending,
        CertificateStatus.notEarned,
      ]);
      expect(page.items.first.downloadable, isTrue);
    });

    test('notifications and unread count', () {
      final page =
          ApiPage.parse(_fixture('notifications'), ApiNotificationDto.fromJson);
      expect(page.items, hasLength(3));
      expect(page.items.where((n) => !n.read), hasLength(2));

      final count = UnreadCountDto.fromJson(
          apiData(_fixture('notifications_unread_count')));
      expect(count.count, 2);
    });

    test('device session and change request', () {
      final session =
          DeviceSessionDto.fromJson(apiData(_fixture('device_session')));
      expect(session.boundToThisDevice, isTrue);
      expect(session.openRequest, isNull);

      final request = DeviceChangeRequestDto.fromJson(
          apiData(_fixture('device_change_request')));
      expect(request.status, DeviceChangeStatus.pending);
    });

    test('empty list fixture parses as an empty page', () {
      final page = ApiPage.parse(_fixture('_empty_list'), CommentDto.fromJson);
      expect(page.items, isEmpty);
      expect(page.total, 0);
      expect(page.currentPage, 1);
    });
  });

  group('parsing is defensive', () {
    test('unknown enum values degrade instead of throwing', () {
      expect(LockReason.parse('something_new'), LockReason.unknown);
      expect(ModerationStatus.parse('shadow_banned'), ModerationStatus.unknown);
      expect(CertificateStatus.parse('mailed'), CertificateStatus.unknown);
      expect(DeviceChangeStatus.parse('escalated'), DeviceChangeStatus.unknown);
    });

    test('absent enum values fall back to the safe default', () {
      expect(LockReason.parse(null), LockReason.none);
      expect(ModerationStatus.parse(null), ModerationStatus.approved);
      expect(CertificateStatus.parse(null), CertificateStatus.notEarned);
      expect(DeviceChangeStatus.parse(null), DeviceChangeStatus.none);
    });

    test('optional fields tolerate null and missing keys', () {
      final dto = LevelDto.fromJson({
        'id': 'lvl_x',
        'number': 9,
        'title': 'Bare level',
      });
      expect(dto.locked, isFalse);
      expect(dto.lockReason, LockReason.none);
      expect(dto.modules, isEmpty);
      expect(dto.description, isNull);
      expect(dto.totalModules, 0);
    });

    test('a missing required field is a ServerFailure, not a crash', () {
      expect(
        () => LevelDto.fromJson({'number': 1, 'title': 'No id'}),
        throwsA(isA<ServerFailure>()),
      );
      expect(
        () => AssessmentResultDto.fromJson({'attempt_id': 'a', 'score': 1}),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('a question with fewer than two options is rejected', () {
      expect(
        () => AssessmentQuestionDto.fromJson({
          'id': 'q',
          'prompt': 'Only one option?',
          'options': [
            {'id': 'a', 'label': 'A'}
          ],
        }),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('an integer sent as a string is still accepted', () {
      final dto = LectureSummaryDto.fromJson({
        'id': 'lec',
        'title': 'Lecture',
        'duration_seconds': '600',
      });
      expect(dto.durationSeconds, 600);
    });

    test('a non-https attachment URL is rejected', () {
      expect(
        () => AttachmentViewUrlDto.fromJson({
          'url': 'http://cdn.example.com/x.pdf',
          'expires_at': '2099-01-01T00:00:00Z',
        }),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
