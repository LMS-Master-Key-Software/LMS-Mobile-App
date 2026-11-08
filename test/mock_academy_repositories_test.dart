import 'package:cources/src/features/dental/data/repositories/mock_academy_repositories.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/mock/mock_api.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

MockApi _api() => MockApi(latency: Duration.zero, slowLatency: Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('happy path', () {
    test('learning tree loads levels, modules and lectures', () async {
      final repo = MockLearningCatalogRepository(_api());
      final result = await repo.myLearning();
      final levels = result.getRight().toNullable();
      expect(levels, isNotNull);
      expect(levels!, hasLength(2));
      expect(levels.first.modules.first.lectures, hasLength(2));
    });

    test('module lookup finds a nested module', () async {
      final repo = MockLearningCatalogRepository(_api());
      final result = await repo.module('mod_assessment');
      expect(result.getRight().toNullable()?.title, 'Patient Assessment');
    });

    test('unknown module is a NotFoundFailure', () async {
      final repo = MockLearningCatalogRepository(_api());
      final result = await repo.module('mod_missing');
      expect(result.getLeft().toNullable(), isA<NotFoundFailure>());
    });

    test('changing the password clears the first-login flags', () async {
      final repo = MockAccountRepository(_api());
      expect(
        (await repo.flags()).getRight().toNullable()?.passwordChangeRequired,
        isTrue,
      );
      final change = await repo.changePassword(
          currentPassword: 'initial-pass', newPassword: 'a-longer-pass');
      expect(change.isRight(), isTrue);
      final after = (await repo.flags()).getRight().toNullable();
      expect(after?.passwordChangeRequired, isFalse);
      expect(after?.isNewlyRegistered, isFalse);
    });

    test('profile update keeps the email and completes the profile', () async {
      final repo = MockAccountRepository(_api());
      final original = (await repo.profile()).getRight().toNullable()!;
      final result = await repo.updateProfile(
        original.copyWith(country: 'Egypt', city: 'Cairo', name: 'New Name'),
      );
      final updated = result.getRight().toNullable();
      expect(updated?.email, original.email);
      expect(updated?.name, 'New Name');
      expect(updated?.country, 'Egypt');
      expect(updated?.profileComplete, isTrue);
      // The change persists for the session.
      expect((await repo.profile()).getRight().toNullable()?.city, 'Cairo');
    });

    test('a new comment comes back pending moderation', () async {
      final repo = MockCommentsRepository(_api());
      final before = (await repo.comments('lectures', 'lec_anatomy'))
          .getRight()
          .toNullable()!;
      final added = await repo.addComment('lectures', 'lec_anatomy', 'Hello');
      expect(added.getRight().toNullable()?.moderationStatus,
          ModerationStatus.pending);
      final after = (await repo.comments('lectures', 'lec_anatomy'))
          .getRight()
          .toNullable()!;
      expect(after.items.length, before.items.length + 1);
      expect(after.items.first.isMine, isTrue);
    });

    test('starting a discussion adds it to the list', () async {
      final repo = MockDiscussionsRepository(_api());
      await repo.start('mod_foundations', title: 'T', body: 'B');
      final threads =
          (await repo.threads('mod_foundations')).getRight().toNullable()!;
      expect(threads.items.first.title, 'T');
      expect(threads.items.first.isMine, isTrue);
    });

    test('assessment grades the answers that were submitted', () async {
      final repo = MockAssessmentsRepository(_api());
      final passed = await repo.submit(
        AssessmentScope.lecture,
        'lec_anatomy',
        {'q1': 'q1_a', 'q2': 'q2_b'},
      );
      final good = passed.getRight().toNullable()!;
      expect(good.score, 2);
      expect(good.passed, isTrue);
      expect(good.certificateId, isNotNull);

      final failed = await repo.submit(
        AssessmentScope.lecture,
        'lec_anatomy',
        {'q1': 'q1_b', 'q2': 'q2_c'},
      );
      final bad = failed.getRight().toNullable()!;
      expect(bad.score, 0);
      expect(bad.passed, isFalse);
      expect(bad.certificateId, isNull);
    });

    test('submitting no answers is a validation failure', () async {
      final repo = MockAssessmentsRepository(_api());
      final result =
          await repo.submit(AssessmentScope.module, 'mod_foundations', {});
      expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    });

    test('marking notifications read lowers the unread count', () async {
      final repo = MockNotificationsRepository(_api());
      expect((await repo.unreadCount()).getRight().toNullable(), 2);
      await repo.markRead('ntf_1');
      expect((await repo.unreadCount()).getRight().toNullable(), 1);
      await repo.markAllRead();
      expect((await repo.unreadCount()).getRight().toNullable(), 0);
    });

    test('a second device change request conflicts', () async {
      final repo = MockDeviceRepository(_api());
      expect(
          (await repo.session()).getRight().toNullable()?.openRequest, isNull);
      final first = await repo.requestChange('New phone');
      expect(first.getRight().toNullable()?.status, DeviceChangeStatus.pending);
      expect((await repo.session()).getRight().toNullable()?.openRequest,
          isNotNull);
      final second = await repo.requestChange('Again');
      expect(second.getLeft().toNullable(), isA<ConflictFailure>());
    });

    test('certificates expose a signed file URL', () async {
      final repo = MockCertificatesRepository(_api());
      final list = (await repo.certificates()).getRight().toNullable()!;
      expect(list, hasLength(3));
      final url = await repo.fileUrl(list.first.id);
      expect(url.getRight().toNullable()?.url.scheme, 'https');
    });
  });

  group('simulated states', () {
    test('empty list', () async {
      final repo = MockLearningCatalogRepository(_api(),
          behavior: MockBehavior.emptyList);
      expect((await repo.myLearning()).getRight().toNullable(), isEmpty);

      final comments =
          MockCommentsRepository(_api(), behavior: MockBehavior.emptyList);
      final page =
          (await comments.comments('lectures', 'x')).getRight().toNullable()!;
      expect(page.items, isEmpty);
    });

    test('403 locked', () async {
      final repo =
          MockLearningCatalogRepository(_api(), behavior: MockBehavior.locked);
      final failure = (await repo.myLearning()).getLeft().toNullable();
      expect(failure, isA<ForbiddenFailure>());
      expect(failure!.message, contains('locked'));
    });

    test('403 device session conflict', () async {
      final repo =
          MockDeviceRepository(_api(), behavior: MockBehavior.deviceConflict);
      final failure = (await repo.session()).getLeft().toNullable();
      expect(failure, isA<ForbiddenFailure>());
      expect(failure!.message, contains('another device'));
    });

    test('422 validation', () async {
      final repo = MockCertificatesRepository(_api(),
          behavior: MockBehavior.validationError);
      final failure = (await repo.certificates()).getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
    });

    test('network error', () async {
      final repo = MockNotificationsRepository(_api(),
          behavior: MockBehavior.networkError);
      expect((await repo.list()).getLeft().toNullable(), isA<NetworkFailure>());
    });

    test('server error', () async {
      final repo = MockCertificatesRepository(_api(),
          behavior: MockBehavior.serverError);
      expect((await repo.certificates()).getLeft().toNullable(),
          isA<ServerFailure>());
    });

    test('slow response still succeeds', () async {
      final repo = MockLearningCatalogRepository(
        MockApi(latency: Duration.zero, slowLatency: Duration.zero),
        behavior: MockBehavior.slow,
      );
      expect((await repo.myLearning()).getRight().toNullable(), hasLength(2));
    });

    test('client-side validation runs before the fixture', () async {
      final account = MockAccountRepository(_api());
      final short = await account.changePassword(
          currentPassword: 'x', newPassword: 'short');
      expect(short.getLeft().toNullable(), isA<ValidationFailure>());

      final profile = (await account.profile()).getRight().toNullable()!;
      final missingCountry = await account.updateProfile(profile);
      expect(missingCountry.getLeft().toNullable(), isA<ValidationFailure>());
    });
  });

  test('mock behaviour parsing accepts the documented dart-define values', () {
    expect(MockBehavior.parse('empty'), MockBehavior.emptyList);
    expect(MockBehavior.parse('locked'), MockBehavior.locked);
    expect(MockBehavior.parse('device_conflict'), MockBehavior.deviceConflict);
    expect(MockBehavior.parse('validation'), MockBehavior.validationError);
    expect(MockBehavior.parse('network'), MockBehavior.networkError);
    expect(MockBehavior.parse('server'), MockBehavior.serverError);
    expect(MockBehavior.parse('slow'), MockBehavior.slow);
    expect(MockBehavior.parse('anything-else'), MockBehavior.success);
    expect(MockBehavior.parse(null), MockBehavior.success);
  });
}
