class DentalQuestion {
  const DentalQuestion(
      this.prompt, this.options, this.correct, this.explanation);
  final String prompt;
  final List<String> options;
  final int correct;
  final String explanation;
}

abstract final class DentalQuestions {
  static const demoPassMark =
      2; // Demo configuration only; client policy unconfirmed.
  static List<DentalQuestion> forLecture(String id) => switch (id) {
        'anatomy' => const [
            DentalQuestion(
                'Which tooth surface faces the tongue?',
                ['Lingual', 'Buccal', 'Occlusal'],
                0,
                'The lingual surface faces the tongue.'),
            DentalQuestion(
                'Which tissue covers the tooth root?',
                ['Enamel', 'Cementum', 'Dentine only'],
                1,
                'Cementum covers the root surface.'),
          ],
        'infection' => const [
            DentalQuestion(
                'When is hand hygiene indicated in a dental clinic?',
                [
                  'Before and after patient contact',
                  'Only at the end of the day',
                  'Only after gloves tear'
                ],
                0,
                'Hand hygiene is needed before and after patient contact.'),
            DentalQuestion(
                'What is a key purpose of standard precautions?',
                [
                  'Reduce transmission risk',
                  'Replace sterilization',
                  'Avoid documentation'
                ],
                0,
                'Standard precautions reduce transmission risk.'),
          ],
        'history' => const [
            DentalQuestion(
                'A dental history should include which item?',
                [
                  'Presenting complaint',
                  'Only the patient age',
                  'Only appointment time'
                ],
                0,
                'The presenting complaint guides assessment.'),
            DentalQuestion(
                'Why review a medication list?',
                [
                  'To identify relevant risks',
                  'To skip medical history',
                  'To choose a chair'
                ],
                0,
                'Medicines can affect dental care and safety.'),
          ],
        'exam' => const [
            DentalQuestion(
                'An intraoral examination includes assessment of:',
                ['Oral soft tissues', 'Only pulse rate', 'Only gait'],
                0,
                'Oral soft tissues are part of the intraoral assessment.'),
            DentalQuestion(
                'Why use a systematic examination sequence?',
                [
                  'To reduce omissions',
                  'To shorten all consultations',
                  'To avoid records'
                ],
                0,
                'A consistent sequence helps reduce omissions.'),
          ],
        _ => const [
            DentalQuestion(
                'What should guide clinical decision making?',
                ['Structured assessment', 'Guesswork', 'Packaging color'],
                0,
                'Structured assessment supports safer decisions.'),
            DentalQuestion(
                'What should be documented after a clinical discussion?',
                ['Relevant findings and plan', 'Only the date', 'Nothing'],
                0,
                'Relevant findings and the plan should be documented.'),
          ],
      };
}
