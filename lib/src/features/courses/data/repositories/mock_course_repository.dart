import '../../domain/entities/medical_course.dart';
import '../../domain/repositories/course_repository.dart';

class MockCourseRepository implements CourseRepository {
  const MockCourseRepository();

  @override
  List<MedicalCourse> get courses => const [
        MedicalCourse(
          id: 'anatomy',
          title: 'Human Anatomy Essentials',
          instructor: 'Dr. Maya Hassan',
          category: 'Anatomy',
          duration: '2 hours',
          lessons: 4,
          rating: 4.8,
          price: 0,
          imageAsset: 'assets/images/figma/course_1.png',
          description:
              'A guided introduction to anatomical language, organ systems, and clinically relevant landmarks for early medical learners.',
          objectives: [
            'Identify major body systems',
            'Use anatomical terminology',
            'Connect structure with clinical practice'
          ],
          lessonItems: [
            MedicalLesson(
                title: 'Anatomical position and planes',
                type: MedicalLessonType.video,
                minutes: 18,
                summary:
                    'Explore the reference positions and planes used in clinical anatomy.',
                resource: 'Anatomy terminology study notes'),
            MedicalLesson(
                title: 'The skeletal system',
                type: MedicalLessonType.document,
                minutes: 24,
                summary:
                    'Read a concise guide to major bones, joints, and common landmarks.',
                resource: 'Skeletal system PDF study guide'),
            MedicalLesson(
                title: 'Cardiovascular landmarks',
                type: MedicalLessonType.video,
                minutes: 21,
                summary: 'Review the position of the heart and major vessels.',
                resource: 'Thoracic landmarks checklist'),
            MedicalLesson(
                title: 'Clinical anatomy case',
                type: MedicalLessonType.caseStudy,
                minutes: 17,
                summary:
                    'Apply anatomical orientation to a fictional clinical case.'),
          ],
        ),
        MedicalCourse(
          id: 'cardiology',
          title: 'Clinical Cardiology Basics',
          instructor: 'Dr. Omar Nasser',
          category: 'Cardiology',
          duration: '3 hours',
          lessons: 4,
          rating: 4.7,
          price: 49,
          imageAsset: 'assets/images/figma/course_2.png',
          description:
              'Build a practical foundation in cardiac assessment, ECG interpretation, and common presentations using educational examples.',
          objectives: [
            'Describe cardiac assessment steps',
            'Recognize basic ECG patterns',
            'Discuss common presentations'
          ],
          lessonItems: [
            MedicalLesson(
                title: 'Cardiac assessment',
                type: MedicalLessonType.video,
                minutes: 23,
                summary:
                    'Review a structured cardiovascular history and examination.',
                resource: 'Assessment checklist'),
            MedicalLesson(
                title: 'ECG fundamentals',
                type: MedicalLessonType.document,
                minutes: 28,
                summary:
                    'Learn the components of an ECG trace with mock examples.',
                resource: 'ECG reference PDF'),
            MedicalLesson(
                title: 'Chest pain approach',
                type: MedicalLessonType.video,
                minutes: 26,
                summary: 'Compare common causes in a fictional teaching case.'),
            MedicalLesson(
                title: 'Clinical case review',
                type: MedicalLessonType.caseStudy,
                minutes: 20,
                summary: 'Apply a structured approach to a simulated case.'),
          ],
        ),
        MedicalCourse(
          id: 'pharmacology',
          title: 'Applied Pharmacology',
          instructor: 'Dr. Lina Farouk',
          category: 'Pharmacology',
          duration: '2 hours',
          lessons: 4,
          rating: 4.9,
          price: 39,
          imageAsset: 'assets/images/figma/course_3.png',
          description:
              'Study medication mechanisms and safe prescribing principles through clear explanations and fictional cases.',
          objectives: [
            'Explain core drug mechanisms',
            'Recognize common safety checks',
            'Review a mock prescription'
          ],
          lessonItems: [
            MedicalLesson(
                title: 'How medicines work',
                type: MedicalLessonType.video,
                minutes: 22,
                summary:
                    'An overview of receptors, dose response, and therapeutic effects.'),
            MedicalLesson(
                title: 'Medication safety',
                type: MedicalLessonType.document,
                minutes: 27,
                summary: 'Study a practical safety checklist.',
                resource: 'Medication safety PDF guide'),
            MedicalLesson(
                title: 'Adverse effects',
                type: MedicalLessonType.video,
                minutes: 19,
                summary:
                    'Learn to recognize and document common adverse effects.'),
            MedicalLesson(
                title: 'Mock prescription review',
                type: MedicalLessonType.caseStudy,
                minutes: 18,
                summary:
                    'Apply safety principles to a fictional prescription.'),
          ],
        ),
      ];
}
