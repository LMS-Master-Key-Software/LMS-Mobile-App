class QuizQuestion {
  const QuizQuestion(
      {required this.prompt,
      required this.options,
      required this.correctIndex,
      required this.explanation});
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class DemoPurchase {
  const DemoPurchase(
      {required this.courseId, required this.price, required this.placedAt});
  final String courseId;
  final int price;
  final DateTime placedAt;
}

enum DemoPaymentOutcome { success, failure, cancelled, alreadyPurchased }
