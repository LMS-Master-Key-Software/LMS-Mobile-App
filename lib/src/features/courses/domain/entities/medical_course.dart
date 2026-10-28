class MedicalCourse {
  const MedicalCourse({
    required this.id,
    required this.title,
    required this.instructor,
    required this.category,
    required this.duration,
    required this.lessons,
    required this.rating,
    required this.imageAsset,
    required this.description,
    required this.price,
    required this.objectives,
    required this.lessonItems,
  });

  final String id;
  final String title;
  final String instructor;
  final String category;
  final String duration;
  final int lessons;
  final double rating;
  final String imageAsset;
  final String description;
  final int price;
  final List<String> objectives;
  final List<MedicalLesson> lessonItems;
  bool get isFree => price == 0;
}

enum MedicalLessonType { video, document, caseStudy }

class MedicalLesson {
  const MedicalLesson(
      {required this.title,
      required this.type,
      required this.minutes,
      required this.summary,
      this.resource});
  final String title;
  final MedicalLessonType type;
  final int minutes;
  final String summary;
  final String? resource;
}
