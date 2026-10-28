import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../courses/domain/entities/medical_course.dart';
import '../../../courses/domain/repositories/course_repository.dart';
import '../../domain/entities/learning_records.dart';
import '../../domain/repositories/learning_repository.dart';

sealed class LearningEvent {
  const LearningEvent();
}

final class FreeEnrollmentRequested extends LearningEvent {
  const FreeEnrollmentRequested(this.courseId);
  final String courseId;
}

final class DemoPaymentRequested extends LearningEvent {
  const DemoPaymentRequested(this.courseId, this.price, this.outcome);
  final String courseId;
  final int price;
  final DemoPaymentOutcome outcome;
}

final class LessonCompletionRequested extends LearningEvent {
  const LessonCompletionRequested(this.courseId, this.lessonIndex);
  final String courseId;
  final int lessonIndex;
}

final class QuizSubmitted extends LearningEvent {
  const QuizSubmitted(this.courseId, this.answers);
  final String courseId;
  final List<int> answers;
}

final class LearningSessionReset extends LearningEvent {
  const LearningSessionReset();
}

class LearningState {
  const LearningState({
    this.enrolledIds = const {},
    this.completedLessons = const {},
    this.quizScores = const {},
    this.quizAnswers = const {},
    this.purchases = const [],
    this.lastPayment,
  });
  final Set<String> enrolledIds;
  final Map<String, Set<int>> completedLessons;
  final Map<String, int> quizScores;
  final Map<String, List<int>> quizAnswers;
  final List<DemoPurchase> purchases;
  final DemoPaymentOutcome? lastPayment;

  bool hasAccess(String courseId) => enrolledIds.contains(courseId);
  int completedCount(String courseId) =>
      completedLessons[courseId]?.length ?? 0;
  bool lessonUnlocked(String courseId, int index) =>
      hasAccess(courseId) &&
      (index == 0 ||
          (completedLessons[courseId]?.contains(index - 1) ?? false));
  double progress(MedicalCourse course) => course.lessonItems.isEmpty
      ? 0
      : completedCount(course.id) / course.lessonItems.length;
  bool certificateEligible(MedicalCourse course) =>
      hasAccess(course.id) &&
      completedCount(course.id) == course.lessonItems.length &&
      (quizScores[course.id] ?? 0) >= 2;

  LearningState copyWith(
          {Set<String>? enrolledIds,
          Map<String, Set<int>>? completedLessons,
          Map<String, int>? quizScores,
          Map<String, List<int>>? quizAnswers,
          List<DemoPurchase>? purchases,
          DemoPaymentOutcome? lastPayment}) =>
      LearningState(
        enrolledIds: enrolledIds ?? this.enrolledIds,
        completedLessons: completedLessons ?? this.completedLessons,
        quizScores: quizScores ?? this.quizScores,
        quizAnswers: quizAnswers ?? this.quizAnswers,
        purchases: purchases ?? this.purchases,
        lastPayment: lastPayment ?? this.lastPayment,
      );
}

class LearningBloc extends Bloc<LearningEvent, LearningState> {
  LearningBloc(this._repository, this._courseRepository)
      : super(const LearningState()) {
    on<FreeEnrollmentRequested>((event, emit) {
      final course = _course(event.courseId);
      if (course == null || !course.isFree) return;
      emit(state.copyWith(enrolledIds: {...state.enrolledIds, event.courseId}));
    });
    on<DemoPaymentRequested>((event, emit) {
      final course = _course(event.courseId);
      if (course == null || course.isFree || course.price != event.price) {
        emit(state.copyWith(lastPayment: DemoPaymentOutcome.failure));
        return;
      }
      final already = state.hasAccess(event.courseId);
      final outcome =
          already ? DemoPaymentOutcome.alreadyPurchased : event.outcome;
      if (outcome == DemoPaymentOutcome.success) {
        emit(state.copyWith(
          enrolledIds: {...state.enrolledIds, event.courseId},
          purchases: [
            ...state.purchases,
            DemoPurchase(
                courseId: event.courseId,
                price: event.price,
                placedAt: DateTime.now())
          ],
          lastPayment: outcome,
        ));
      } else {
        emit(state.copyWith(lastPayment: outcome));
      }
    });
    on<LessonCompletionRequested>((event, emit) {
      final course = _course(event.courseId);
      if (course == null ||
          event.lessonIndex < 0 ||
          event.lessonIndex >= course.lessonItems.length) {
        return;
      }
      if (!state.lessonUnlocked(event.courseId, event.lessonIndex)) return;
      emit(state.copyWith(completedLessons: {
        ...state.completedLessons,
        event.courseId: {
          ...?state.completedLessons[event.courseId],
          event.lessonIndex
        },
      }));
    });
    on<QuizSubmitted>((event, emit) {
      if (_course(event.courseId) == null || !state.hasAccess(event.courseId)) {
        return;
      }
      final questions = _repository.questionsFor(event.courseId);
      var score = 0;
      for (var i = 0; i < questions.length && i < event.answers.length; i++) {
        if (questions[i].correctIndex == event.answers[i]) score++;
      }
      emit(state.copyWith(
        quizScores: {...state.quizScores, event.courseId: score},
        quizAnswers: {
          ...state.quizAnswers,
          event.courseId: List.of(event.answers)
        },
      ));
    });
    on<LearningSessionReset>((event, emit) => emit(const LearningState()));
  }
  final LearningRepository _repository;
  final CourseRepository _courseRepository;
  MedicalCourse? _course(String id) {
    for (final course in _courseRepository.courses) {
      if (course.id == id) return course;
    }
    return null;
  }

  List<QuizQuestion> questionsFor(String courseId) =>
      _repository.questionsFor(courseId);
}
