class DentalLecture {
  const DentalLecture(this.id, this.title, this.minutes, this.summary);
  final String id;
  final String title;
  final int minutes;
  final String summary;
}

class DentalModule {
  const DentalModule(
      this.id, this.level, this.title, this.description, this.lectures);
  final String id;
  final int level;
  final String title;
  final String description;
  final List<DentalLecture> lectures;
}

abstract final class DentalCatalog {
  static const modules = <DentalModule>[
    DentalModule(
        'foundations',
        1,
        'Dental Foundations',
        'Core concepts for fellowship preparation using fictional teaching cases.',
        [
          DentalLecture('anatomy', 'Oral anatomy and landmarks', 22,
              'Review dentition, oral tissues and landmarks used in clinical examination.'),
          DentalLecture('infection', 'Infection prevention in dental care', 18,
              'Explore standard precautions through a simulated clinic scenario.'),
        ]),
    DentalModule('assessment', 1, 'Patient Assessment',
        'Structured history and examination for dental candidates.', [
      DentalLecture('history', 'Taking a dental history', 20,
          'Practice a clear history using a fictional patient case.'),
      DentalLecture('exam', 'Extraoral and intraoral examination', 24,
          'Review a systematic examination sequence.'),
    ]),
    DentalModule('restorative', 2, 'Restorative Decision Making',
        'Advanced restorative principles in simulated cases.', [
      DentalLecture('diagnosis', 'Restorative diagnosis', 27,
          'Compare clinical findings and treatment considerations.'),
      DentalLecture('planning', 'Treatment planning discussion', 25,
          'Build a structured plan for a fictional case.'),
    ]),
    DentalModule('surgery', 2, 'Oral Surgery Principles',
        'Case-led review of safe oral surgery principles.', [
      DentalLecture('assessment', 'Pre-operative assessment', 23,
          'Review risk assessment using a fictional patient.'),
      DentalLecture('aftercare', 'Post-operative advice', 19,
          'Explain clear aftercare advice in a simulated scenario.'),
    ]),
  ];

  static DentalModule? module(String id) {
    for (final item in modules) {
      if (item.id == id) return item;
    }
    return null;
  }

  static DentalLecture? lecture(String moduleId, String lectureId) {
    final parent = module(moduleId);
    if (parent == null) return null;
    for (final item in parent.lectures) {
      if (item.id == lectureId) return item;
    }
    return null;
  }
}
