import 'package:flutter_bloc/flutter_bloc.dart';

class StudyState {
  const StudyState({
    this.weeklyGoal = 3,
    this.studyDays = const {1, 3, 5},
    this.notes = const {},
    this.bookmarkedLessons = const {},
    this.savedQuestions = const {},
    this.recentCourses = const [],
    this.practiceScores = const [],
    this.wrongQuestionIds = const {},
    this.flashcardScores = const [],
    this.reminders = true,
    this.discussions = const {},
  });

  final int weeklyGoal;
  final Set<int> studyDays;
  final Map<String, String> notes;
  final Set<String> bookmarkedLessons;
  final Set<String> savedQuestions;
  final List<String> recentCourses;
  final List<int> practiceScores;
  final Set<String> wrongQuestionIds;
  final List<int> flashcardScores;
  final bool reminders;
  final Map<String, List<String>> discussions;

  StudyState copyWith({
    int? weeklyGoal,
    Set<int>? studyDays,
    Map<String, String>? notes,
    Set<String>? bookmarkedLessons,
    Set<String>? savedQuestions,
    List<String>? recentCourses,
    List<int>? practiceScores,
    Set<String>? wrongQuestionIds,
    List<int>? flashcardScores,
    bool? reminders,
    Map<String, List<String>>? discussions,
  }) =>
      StudyState(
        weeklyGoal: weeklyGoal ?? this.weeklyGoal,
        studyDays: studyDays ?? this.studyDays,
        notes: notes ?? this.notes,
        bookmarkedLessons: bookmarkedLessons ?? this.bookmarkedLessons,
        savedQuestions: savedQuestions ?? this.savedQuestions,
        recentCourses: recentCourses ?? this.recentCourses,
        practiceScores: practiceScores ?? this.practiceScores,
        wrongQuestionIds: wrongQuestionIds ?? this.wrongQuestionIds,
        flashcardScores: flashcardScores ?? this.flashcardScores,
        reminders: reminders ?? this.reminders,
        discussions: discussions ?? this.discussions,
      );
}

class StudyCubit extends Cubit<StudyState> {
  StudyCubit() : super(const StudyState());

  void setGoal(int value) =>
      emit(state.copyWith(weeklyGoal: value.clamp(1, 7)));
  void toggleDay(int day) {
    final days = {...state.studyDays};
    days.contains(day) ? days.remove(day) : days.add(day);
    emit(state.copyWith(studyDays: days));
  }

  void saveNote(String courseId, int lesson, String value) {
    final key = '$courseId:$lesson';
    final notes = {...state.notes};
    value.trim().isEmpty ? notes.remove(key) : notes[key] = value.trim();
    emit(state.copyWith(notes: notes));
  }

  void toggleLesson(String courseId, int lesson) {
    final key = '$courseId:$lesson';
    final ids = {...state.bookmarkedLessons};
    ids.contains(key) ? ids.remove(key) : ids.add(key);
    emit(state.copyWith(bookmarkedLessons: ids));
  }

  void toggleQuestion(String id) {
    final ids = {...state.savedQuestions};
    ids.contains(id) ? ids.remove(id) : ids.add(id);
    emit(state.copyWith(savedQuestions: ids));
  }

  void viewCourse(String id) {
    emit(state.copyWith(
        recentCourses: [id, ...state.recentCourses.where((item) => item != id)]
            .take(5)
            .toList()));
  }

  void recordPractice(int score, Set<String> wrongIds) => emit(state.copyWith(
        practiceScores: [...state.practiceScores, score],
        wrongQuestionIds: {...state.wrongQuestionIds, ...wrongIds},
      ));

  void recordFlashcards(int remembered) => emit(
      state.copyWith(flashcardScores: [...state.flashcardScores, remembered]));

  void setReminders(bool value) => emit(state.copyWith(reminders: value));
  void askQuestion(String courseId, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    emit(state.copyWith(discussions: {
      ...state.discussions,
      courseId: [...?state.discussions[courseId], trimmed],
    }));
  }

  void reset() => emit(const StudyState());
}
