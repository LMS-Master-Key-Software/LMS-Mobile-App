import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/domain/dental_catalog.dart';
import 'package:cources/src/features/dental/domain/course_entitlement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('candidate demo state', () {
    late CandidateCubit candidate;
    setUp(() => candidate = CandidateCubit());
    tearDown(() => candidate.close());

    test('profile, document and approval states stay consistent', () {
      expect(candidate.state.status, VerificationStatus.unregistered);
      candidate.beginDemo(false);
      expect(candidate.state.status, VerificationStatus.unregistered);
      candidate.beginDemo(true);
      expect(candidate.state.status, VerificationStatus.profileIncomplete);
      expect(
          candidate.saveProfile(
              name: '', email: 'bad', phone: '', education: ''),
          false);
      expect(
          candidate.saveProfile(
              name: 'Sara Ali',
              email: 'sara@example.test',
              phone: '',
              education: ''),
          true);
      expect(candidate.state.status, VerificationStatus.notSubmitted);
      candidate.selectDemoDocument('student_identity_demo.pdf');
      candidate.beginUpload();
      expect(candidate.state.status, VerificationStatus.uploading);
      candidate.finishDemoUpload();
      expect(candidate.state.status, VerificationStatus.pending);
      candidate.beginUpload();
      candidate.failDemoUpload();
      expect(candidate.state.status, VerificationStatus.pending);
      candidate.beginUpload();
      candidate.finishDemoUpload();
      expect(candidate.state.status, VerificationStatus.pending);
      expect(candidate.state.canBrowseLevel(1), false);
      candidate.setDemoScenario(VerificationStatus.rejected);
      expect(candidate.state.rejectionReason, isNotEmpty);
      candidate.setDemoScenario(VerificationStatus.approved, level: 1);
      expect(candidate.state.canBrowseLevel(1), true);
      expect(
          candidate.state.canAccessCourse(DentalCatalog.module('foundations')!),
          false);
      expect(candidate.state.canBrowseLevel(2), false);
    });

    test('cancel and failure preserve the previous verification state', () {
      candidate.beginDemo(true);
      candidate.saveProfile(
          name: 'Sara', email: 'sara@example.test', phone: '', education: '');
      candidate.selectDemoDocument('student_identity_demo.pdf');
      candidate.beginUpload();
      candidate.cancelDemoUpload();
      expect(candidate.state.status, VerificationStatus.notSubmitted);

      candidate.setDemoScenario(VerificationStatus.rejected);
      candidate.beginUpload();
      candidate.failDemoUpload();
      expect(candidate.state.status, VerificationStatus.rejected);
      expect(candidate.state.rejectionReason, isNotEmpty);

      candidate.setDemoScenario(VerificationStatus.blocked);
      candidate.beginUpload();
      expect(candidate.state.status, VerificationStatus.blocked);
    });

    test('discussion reports stay scoped to an entitled course', () {
      candidate.setDemoScenario(VerificationStatus.approved, level: 1);
      candidate.activateDemoCourse('foundations');
      expect(
          candidate.reportAsk('anatomy', 'sample_anatomy_1', 'spam'), isTrue);
      expect(
          candidate.reportCourseMessage(
              'foundations', 'sample_foundations_1', 'other'),
          isTrue);
      expect(candidate.state.reportedPosts['ask:anatomy:sample_anatomy_1'],
          'spam');
      expect(
          candidate
              .state.reportedPosts['course:foundations:sample_foundations_1'],
          'other');
      expect(candidate.reportAsk('anatomy', 'missing', 'spam'), isFalse);
      candidate.setDemoCourseStatus(
          'foundations', CourseEntitlementStatus.revoked);
      expect(
          candidate.reportAsk('anatomy', 'sample_anatomy_1', 'other'), isFalse);
      expect(
          candidate.reportCourseMessage(
              'foundations', 'sample_foundations_1', 'spam'),
          isFalse);
    });

    test('replies require a parent in the same protected discussion', () {
      candidate.setDemoScenario(VerificationStatus.approved, level: 1);
      candidate.activateDemoCourse('foundations');
      expect(
          candidate.ask('anatomy', 'A question', parentId: 'missing'), isFalse);
      expect(candidate.message('foundations', 'A reply', parentId: 'missing'),
          isFalse);
      expect(candidate.ask('anatomy', 'A question'), isTrue);
      expect(
          candidate.message('foundations', 'A reply',
              parentId: 'sample_foundations_1'),
          isTrue);
      candidate.setDemoCourseStatus(
          'foundations', CourseEntitlementStatus.revoked);
      expect(candidate.ask('anatomy', 'Denied'), isFalse);
      expect(candidate.message('foundations', 'Denied'), isFalse);
    });

    test(
        'device restrictions and reset are not bypassed by local content state',
        () {
      candidate.setDemoScenario(VerificationStatus.approved, level: 2);
      candidate.activateDemoCourse('restorative');
      candidate.setDemoDevice(DeviceStatus.mismatch);
      expect(
          candidate.state.canAccessCourse(DentalCatalog.module('restorative')!),
          false);
      candidate.setDemoDevice(DeviceStatus.resetRequired);
      expect(
          candidate.state.canAccessCourse(DentalCatalog.module('restorative')!),
          false);
      candidate.setDemoDevice(DeviceStatus.restored);
      expect(
          candidate.state.canAccessCourse(DentalCatalog.module('restorative')!),
          true);
      candidate.savePosition('diagnosis', 73);
      candidate.completeLecture('diagnosis');
      expect(candidate.state.positions['diagnosis'], 73);
      expect(candidate.state.completed, contains('diagnosis'));
      candidate.reset();
      expect(candidate.state.positions, isEmpty);
      expect(candidate.state.status, VerificationStatus.unregistered);
    });

    test('quiz attempts and separate lecture Ask and course conversation', () {
      candidate.submitQuiz('anatomy', [0, 2]);
      expect(candidate.state.quizAttempts, isEmpty);
      candidate.setDemoScenario(VerificationStatus.approved, level: 1);
      candidate.activateDemoCourse('foundations');
      candidate.submitQuiz('anatomy', [0, 2]);
      candidate.submitQuiz('anatomy', [0, 1]);
      expect(candidate.state.quizAttempts['anatomy'], [1, 2]);
      expect(candidate.state.quizAnswers['anatomy'], [0, 1]);
      candidate.ask('anatomy', 'Which landmark is used?');
      final question = candidate.state.asks['anatomy']!.last;
      candidate.ask('anatomy', 'The mental foramen?', parentId: question.id);
      candidate.message('foundations', 'General course discussion');
      expect(candidate.state.asks['anatomy'], hasLength(4));
      expect(candidate.state.conversations['foundations'], hasLength(2));
      expect(candidate.state.conversations['anatomy'], isNull);
    });

    test('recent lecture history respects level access and resets per demo',
        () {
      candidate.markLectureViewed('anatomy');
      expect(candidate.state.recentLectures, isEmpty);
      candidate.setDemoScenario(VerificationStatus.approved, level: 1);
      candidate.activateDemoCourse('foundations');
      candidate.markLectureViewed('anatomy');
      candidate.savePosition('infection', 135);
      candidate.markLectureViewed('anatomy');
      candidate.completeLecture('anatomy');
      candidate.markLectureViewed('diagnosis');
      expect(candidate.state.recentLectures, ['anatomy', 'infection']);
      expect(candidate.state.positions['infection'], 135);
      expect(candidate.state.completed, contains('anatomy'));
      candidate.reset();
      expect(candidate.state.recentLectures, isEmpty);
    });

    test(
        'individual entitlements, dates and revocation control every operation',
        () {
      final foundations = DentalCatalog.module('foundations')!;
      final assessment = DentalCatalog.module('assessment')!;
      final now = DateTime.utc(2026, 10, 26);
      candidate.setDemoScenario(VerificationStatus.approved, level: 1);
      expect(candidate.state.canBrowseLevel(1), true);
      expect(candidate.state.canAccessCourse(foundations, now: now), false);
      candidate.activateDemoCourse('foundations',
          activatedAt: now.subtract(const Duration(days: 1)),
          expiresAt: now.add(const Duration(days: 1)));
      expect(candidate.state.canAccessCourse(foundations, now: now), true);
      expect(candidate.state.canAccessCourse(assessment, now: now), false);
      candidate.submitQuiz('history', [0, 1]);
      candidate.message('assessment', 'Denied');
      expect(candidate.state.quizAttempts['history'], isNull);
      expect(candidate.state.conversations['assessment'], isNull);
      candidate.activateDemoCourse('assessment',
          activatedAt: now.subtract(const Duration(days: 1)));
      expect(candidate.state.canAccessCourse(assessment, now: now), true);
      expect(candidate.state.entitlements, hasLength(2));
      expect(
          candidate.state.entitlementStatus('foundations',
              now: now.add(const Duration(days: 1))),
          CourseEntitlementStatus.expired);
      candidate.setDemoCourseStatus(
          'foundations', CourseEntitlementStatus.revoked);
      expect(candidate.state.canAccessCourse(foundations), false);
      candidate.savePosition('anatomy', 30);
      candidate.submitQuiz('anatomy', [0, 1]);
      candidate.ask('anatomy', 'Denied');
      candidate.message('foundations', 'Denied');
      expect(candidate.state.positions['anatomy'], isNull);
      expect(candidate.state.quizAttempts['anatomy'], isNull);
      expect(candidate.state.asks['anatomy'], hasLength(2));
      expect(candidate.state.conversations['foundations'], hasLength(1));
      candidate.setDemoCourseStatus(
          'assessment', CourseEntitlementStatus.suspended);
      expect(candidate.state.canAccessCourse(assessment), false);
    });
  });
}
