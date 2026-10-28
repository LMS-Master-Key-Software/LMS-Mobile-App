import '../../domain/entities/learning_records.dart';
import '../../domain/repositories/learning_repository.dart';

class MockLearningRepository implements LearningRepository {
  const MockLearningRepository();

  @override
  List<QuizQuestion> questionsFor(String courseId) => switch (courseId) {
        'anatomy' => const [
            QuizQuestion(
                prompt:
                    'Which plane divides the body into left and right portions?',
                options: ['Sagittal', 'Coronal', 'Transverse', 'Oblique'],
                correctIndex: 0,
                explanation:
                    'A sagittal plane separates left and right portions.'),
            QuizQuestion(
                prompt: 'Which structure protects the brain?',
                options: ['Skull', 'Scapula', 'Femur', 'Sternum'],
                correctIndex: 0,
                explanation: 'The skull surrounds and protects the brain.'),
            QuizQuestion(
                prompt: 'Where is the heart located?',
                options: [
                  'Mediastinum',
                  'Pelvis',
                  'Abdominal cavity',
                  'Cranial cavity'
                ],
                correctIndex: 0,
                explanation:
                    'The heart lies in the mediastinum of the thorax.'),
          ],
        'cardiology' => const [
            QuizQuestion(
                prompt: 'Which test records electrical activity of the heart?',
                options: ['ECG', 'Spirometry', 'Audiometry', 'Urinalysis'],
                correctIndex: 0,
                explanation: 'An ECG records cardiac electrical activity.'),
            QuizQuestion(
                prompt: 'Which pulse is commonly assessed at the wrist?',
                options: ['Radial', 'Femoral', 'Carotid', 'Popliteal'],
                correctIndex: 0,
                explanation:
                    'The radial artery is commonly palpated at the wrist.'),
            QuizQuestion(
                prompt: 'What should a structured chest pain history include?',
                options: [
                  'Onset and character',
                  'Only age',
                  'Only temperature',
                  'Only height'
                ],
                correctIndex: 0,
                explanation:
                    'Onset and character are key parts of a structured symptom history.'),
          ],
        'pharmacology' => const [
            QuizQuestion(
                prompt:
                    'What should be checked first when reviewing a medicine order?',
                options: [
                  'Packaging color',
                  'Patient identity',
                  'Manufacturer logo',
                  'Shelf position'
                ],
                correctIndex: 1,
                explanation:
                    'Confirming patient identity is a core medication safety step.'),
            QuizQuestion(
                prompt: 'What describes an unwanted effect of a medicine?',
                options: [
                  'Adverse effect',
                  'Indication',
                  'Route',
                  'Formulation'
                ],
                correctIndex: 0,
                explanation:
                    'An adverse effect is an unwanted response to a medicine.'),
            QuizQuestion(
                prompt: 'Why review a patient’s medication list?',
                options: [
                  'To identify interactions',
                  'To change all doses',
                  'To avoid documentation',
                  'To select packaging'
                ],
                correctIndex: 0,
                explanation:
                    'A medication review can identify potential interactions and safety issues.'),
          ],
        _ => const [],
      };
}
