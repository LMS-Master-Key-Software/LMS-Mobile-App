import 'package:cources/src/features/courses/data/repositories/mock_course_repository.dart';
import 'package:cources/src/features/learning/data/repositories/mock_learning_repository.dart';
import 'package:cources/src/features/learning/domain/entities/learning_records.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final courses = const MockCourseRepository().courses;
  final anatomy = courses.firstWhere((course) => course.id == 'anatomy');
  final cardiology = courses.firstWhere((course) => course.id == 'cardiology');

  test('free enrollment unlocks first lesson and tracks sequential progress',
      () async {
    final bloc = LearningBloc(
        const MockLearningRepository(), const MockCourseRepository());
    addTearDown(bloc.close);
    expect(bloc.state.lessonUnlocked(anatomy.id, 0), isFalse);
    bloc.add(FreeEnrollmentRequested(anatomy.id));
    await bloc.stream.firstWhere((state) => state.hasAccess(anatomy.id));
    expect(bloc.state.lessonUnlocked(anatomy.id, 0), isTrue);
    expect(bloc.state.lessonUnlocked(anatomy.id, 1), isFalse);
    bloc.add(LessonCompletionRequested(anatomy.id, 2));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.completedCount(anatomy.id), 0);
    bloc.add(LessonCompletionRequested(anatomy.id, 0));
    await bloc.stream
        .firstWhere((state) => state.completedCount(anatomy.id) == 1);
    expect(bloc.state.lessonUnlocked(anatomy.id, 1), isTrue);
  });

  test(
      'mock payment failures and cancellations grant no access; success grants once',
      () async {
    final bloc = LearningBloc(
        const MockLearningRepository(), const MockCourseRepository());
    addTearDown(bloc.close);
    bloc.add(DemoPaymentRequested(
        cardiology.id, cardiology.price, DemoPaymentOutcome.failure));
    await bloc.stream
        .firstWhere((state) => state.lastPayment == DemoPaymentOutcome.failure);
    expect(bloc.state.hasAccess(cardiology.id), isFalse);
    bloc.add(DemoPaymentRequested(
        cardiology.id, cardiology.price, DemoPaymentOutcome.cancelled));
    await bloc.stream.firstWhere(
        (state) => state.lastPayment == DemoPaymentOutcome.cancelled);
    expect(bloc.state.purchases, isEmpty);
    bloc.add(DemoPaymentRequested(
        cardiology.id, cardiology.price, DemoPaymentOutcome.success));
    await bloc.stream.firstWhere((state) => state.hasAccess(cardiology.id));
    expect(bloc.state.purchases, hasLength(1));
    bloc.add(DemoPaymentRequested(
        cardiology.id, cardiology.price, DemoPaymentOutcome.success));
    await bloc.stream.firstWhere(
        (state) => state.lastPayment == DemoPaymentOutcome.alreadyPurchased);
    expect(bloc.state.purchases, hasLength(1));
  });

  test('passing quiz and completing every lesson unlocks demo certificate',
      () async {
    final bloc = LearningBloc(
        const MockLearningRepository(), const MockCourseRepository());
    addTearDown(bloc.close);
    bloc.add(FreeEnrollmentRequested(anatomy.id));
    await bloc.stream.firstWhere((state) => state.hasAccess(anatomy.id));
    bloc.add(const QuizSubmitted('anatomy', [0, 0, 1]));
    await bloc.stream.firstWhere((state) => state.quizScores[anatomy.id] == 2);
    expect(bloc.state.certificateEligible(anatomy), isFalse);
    for (var index = 0; index < anatomy.lessonItems.length; index++) {
      bloc.add(LessonCompletionRequested(anatomy.id, index));
      await bloc.stream
          .firstWhere((state) => state.completedCount(anatomy.id) == index + 1);
    }
    expect(bloc.state.certificateEligible(anatomy), isTrue);
    expect(bloc.state.quizAnswers[anatomy.id], [0, 0, 1]);
  });

  test('paid courses reject free enrollment and reset clears demo access',
      () async {
    final bloc = LearningBloc(
        const MockLearningRepository(), const MockCourseRepository());
    addTearDown(bloc.close);
    bloc.add(FreeEnrollmentRequested(cardiology.id));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.hasAccess(cardiology.id), isFalse);
    bloc.add(FreeEnrollmentRequested(anatomy.id));
    await bloc.stream.firstWhere((state) => state.hasAccess(anatomy.id));
    bloc.add(LessonCompletionRequested(anatomy.id, 99));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.completedCount(anatomy.id), 0);
    bloc.add(const LearningSessionReset());
    await bloc.stream.firstWhere((state) => !state.hasAccess(anatomy.id));
    expect(bloc.state.purchases, isEmpty);
  });
}
