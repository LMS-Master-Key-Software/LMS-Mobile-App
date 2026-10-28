import '../entities/medical_course.dart';

abstract class CourseRepository {
  List<MedicalCourse> get courses;
}
