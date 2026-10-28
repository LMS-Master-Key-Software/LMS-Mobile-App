import '../entities/learning_records.dart';

abstract interface class LearningRepository {
  List<QuizQuestion> questionsFor(String courseId);
}
