import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/features/learning/domain/entities/learning_records.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';

class StudyToolsScreen extends StatelessWidget {
  const StudyToolsScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'wave.studyTools'.tr(), children: [
        MedicalPanel(
            child: AppListTile(
                title: 'wave.flashcards'.tr(),
                subtitle: 'wave.flashcardsHint'.tr(),
                leading: const Icon(Icons.style_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('flashcards'))),
        MedicalPanel(
            child: AppListTile(
                title: 'wave.questionBank'.tr(),
                subtitle: 'wave.questionBankHint'.tr(),
                leading: const Icon(Icons.quiz_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('questionBank'))),
        MedicalPanel(
            child: AppListTile(
                title: 'wave.savedQuestions'.tr(),
                leading: const Icon(Icons.bookmark_border),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('savedQuestions'))),
        MedicalPanel(
            child: AppListTile(
                title: 'wave.wrongAnswers'.tr(),
                leading: const Icon(Icons.replay_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('wrongAnswers'))),
        MedicalPanel(
            child: AppListTile(
                title: 'wave.bookmarkedLessons'.tr(),
                leading: const Icon(Icons.bookmarks_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('bookmarkedLessons'))),
      ]);
}

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({super.key});
  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  String? selectedCourse;
  @override
  Widget build(BuildContext context) {
    final courses = context.read<CourseBloc>().state.courses;
    final bloc = context.read<LearningBloc>();
    return MedicalScreen(title: 'wave.questionBank'.tr(), children: [
      Text('wave.practiceNotice'.tr()),
      Wrap(spacing: AppSpacing.sm, children: [
        ChoiceChip(
            label: Text('medical.all'.tr()),
            selected: selectedCourse == null,
            onSelected: (_) => setState(() => selectedCourse = null)),
        for (final course in courses)
          ChoiceChip(
              label: Text(course.category),
              selected: selectedCourse == course.id,
              onSelected: (_) => setState(() => selectedCourse = course.id)),
      ]),
      for (final course in courses.where(
          (item) => selectedCourse == null || item.id == selectedCourse)) ...[
        MedicalHeading(course.category),
        for (final (index, question) in bloc.questionsFor(course.id).indexed)
          MedicalPanel(
              child: AppListTile(
            title: question.prompt,
            subtitle: course.title,
            leading: IconButton(
                tooltip: 'wave.saveQuestion'.tr(),
                onPressed: () => context
                    .read<StudyCubit>()
                    .toggleQuestion('${course.id}:$index'),
                icon: Icon(context
                        .watch<StudyCubit>()
                        .state
                        .savedQuestions
                        .contains('${course.id}:$index')
                    ? Icons.bookmark
                    : Icons.bookmark_border)),
            onTap: () => context
                .pushNamed('practice', pathParameters: {'id': course.id}),
          )),
        AppButton(
            label: 'wave.startPractice'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context
                .pushNamed('practice', pathParameters: {'id': course.id})),
      ],
    ]);
  }
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.courseId});
  final String courseId;
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int current = 0;
  final Map<int, int> answers = {};
  @override
  Widget build(BuildContext context) {
    final questions =
        context.read<LearningBloc>().questionsFor(widget.courseId);
    if (questions.isEmpty) {
      return MedicalScreen(title: 'wave.practice'.tr(), children: [
        MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'wave.noQuestions'.tr(),
            message: 'wave.tryAnother'.tr())
      ]);
    }
    final question = questions[current];
    return MedicalScreen(title: 'wave.practice'.tr(), children: [
      Text('${current + 1} / ${questions.length}',
          style: context.textTheme.titleMedium),
      MedicalPanel(child: MedicalHeading(question.prompt)),
      for (final (index, option) in question.options.indexed)
        MedicalPanel(
            child: AppListTile(
          title: option,
          leading: Icon(
              answers[current] == index
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: context.colors.primary),
          onTap: () => setState(() => answers[current] = index),
        )),
      Row(children: [
        if (current > 0)
          Expanded(
              child: AppButton(
                  label: 'wave.previous'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () => setState(() => current--))),
        if (current > 0) SizedBox(width: AppSpacing.sm),
        Expanded(
            child: AppButton(
                label: current == questions.length - 1
                    ? 'wave.finish'.tr()
                    : 'wave.next'.tr(),
                onPressed: answers[current] == null
                    ? null
                    : () {
                        if (current < questions.length - 1) {
                          setState(() => current++);
                          return;
                        }
                        final wrong = <String>{};
                        var score = 0;
                        for (final (index, item) in questions.indexed) {
                          if (answers[index] == item.correctIndex) {
                            score++;
                          } else {
                            wrong.add('${widget.courseId}:$index');
                          }
                        }
                        context.read<StudyCubit>().recordPractice(score, wrong);
                        context.pushReplacementNamed('practiceResult',
                            pathParameters: {'id': widget.courseId});
                      })),
      ]),
    ]);
  }
}

class PracticeResultScreen extends StatelessWidget {
  const PracticeResultScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final scores = context.watch<StudyCubit>().state.practiceScores;
    final total = context.read<LearningBloc>().questionsFor(courseId).length;
    return MedicalScreen(title: 'wave.practiceResults'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        Icon(Icons.insights_outlined,
            size: AppSpacing.xxxl, color: context.colors.primary),
        SizedBox(height: AppSpacing.md),
        MedicalHeading(scores.isEmpty ? '—' : '${scores.last} / $total'),
        Text('wave.practiceResultHint'.tr()),
      ])),
      AppButton(
          label: 'wave.reviewWrong'.tr(),
          onPressed: () => context.pushNamed('wrongAnswers')),
      AppButton(
          label: 'wave.retry'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushReplacementNamed('practice',
              pathParameters: {'id': courseId})),
      AppButton(
          label: 'wave.questionBank'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('questionBank')),
    ]);
  }
}

class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({super.key, required this.wrong});
  final bool wrong;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyCubit>().state;
    final ids = wrong ? state.wrongQuestionIds : state.savedQuestions;
    final courses = context.read<CourseBloc>().state.courses;
    final bank = context.read<LearningBloc>();
    return MedicalScreen(
        title: wrong ? 'wave.wrongAnswers'.tr() : 'wave.savedQuestions'.tr(),
        children: [
          if (ids.isEmpty)
            MedicalEmpty(
                icon: Icons.quiz_outlined,
                title: 'wave.nothingHere'.tr(),
                message: 'wave.questionsEmptyHint'.tr(),
                action: AppButton(
                    label: 'wave.questionBank'.tr(),
                    onPressed: () => context.pushNamed('questionBank'))),
          for (final id in ids)
            Builder(builder: (context) {
              final parts = id.split(':');
              final course =
                  courses.where((item) => item.id == parts.first).firstOrNull;
              final index =
                  parts.length > 1 ? int.tryParse(parts[1]) ?? -1 : -1;
              final questions = course == null
                  ? <QuizQuestion>[]
                  : bank.questionsFor(course.id);
              if (course == null || index < 0 || index >= questions.length) {
                return const SizedBox.shrink();
              }
              final question = questions[index];
              return MedicalPanel(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(course.category,
                        style: TextStyle(color: context.colors.primary)),
                    SizedBox(height: AppSpacing.sm),
                    MedicalHeading(question.prompt),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                        '${'wave.answer'.tr()}: ${question.options[question.correctIndex]}'),
                    Text(question.explanation),
                    TextButton(
                        onPressed: () => context.pushNamed('practice',
                            pathParameters: {'id': course.id}),
                        child: Text('wave.practiceAgain'.tr())),
                  ]));
            }),
        ]);
  }
}

class FlashcardDecksScreen extends StatelessWidget {
  const FlashcardDecksScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final courses = context.read<CourseBloc>().state.courses;
    return MedicalScreen(title: 'wave.flashcards'.tr(), children: [
      Text('wave.flashcardsHint'.tr()),
      for (final course in courses)
        MedicalPanel(
            child: AppListTile(
          title: course.category,
          subtitle:
              '${context.read<LearningBloc>().questionsFor(course.id).length} ${'wave.cards'.tr()}',
          leading: Icon(Icons.style_outlined, color: context.colors.primary),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context
              .pushNamed('flashcardStudy', pathParameters: {'id': course.id}),
        )),
    ]);
  }
}

class FlashcardStudyScreen extends StatefulWidget {
  const FlashcardStudyScreen({super.key, required this.courseId});
  final String courseId;
  @override
  State<FlashcardStudyScreen> createState() => _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends State<FlashcardStudyScreen> {
  int current = 0;
  int remembered = 0;
  bool revealed = false;
  @override
  Widget build(BuildContext context) {
    final cards = context.read<LearningBloc>().questionsFor(widget.courseId);
    if (cards.isEmpty) {
      return MedicalScreen(
          title: 'wave.flashcards'.tr(),
          children: [Text('wave.noQuestions'.tr())]);
    }
    final card = cards[current];
    return MedicalScreen(title: 'wave.flashcards'.tr(), children: [
      Text('${current + 1} / ${cards.length}'),
      MedicalPanel(
          child: Column(children: [
        SizedBox(height: AppSpacing.xl),
        MedicalHeading(card.prompt),
        SizedBox(height: AppSpacing.xl),
        if (revealed) ...[
          Text(card.options[card.correctIndex],
              style: context.textTheme.titleLarge
                  ?.copyWith(color: context.colors.primary)),
          SizedBox(height: AppSpacing.sm),
          Text(card.explanation),
        ] else
          AppButton(
              label: 'wave.revealAnswer'.tr(),
              onPressed: () => setState(() => revealed = true)),
        SizedBox(height: AppSpacing.xl),
      ])),
      if (revealed)
        Row(children: [
          Expanded(
              child: AppButton(
                  label: 'wave.studyAgain'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () => _advance(context, cards.length, false))),
          SizedBox(width: AppSpacing.sm),
          Expanded(
              child: AppButton(
                  label: 'wave.remembered'.tr(),
                  onPressed: () => _advance(context, cards.length, true))),
        ]),
    ]);
  }

  void _advance(BuildContext context, int total, bool knew) {
    if (knew) remembered++;
    if (current + 1 == total) {
      context.read<StudyCubit>().recordFlashcards(remembered);
      context.pushReplacementNamed('flashcardResult',
          pathParameters: {'id': widget.courseId});
    } else {
      setState(() {
        current++;
        revealed = false;
      });
    }
  }
}

class FlashcardResultScreen extends StatelessWidget {
  const FlashcardResultScreen({super.key, required this.courseId});
  final String courseId;
  @override
  Widget build(BuildContext context) {
    final scores = context.watch<StudyCubit>().state.flashcardScores;
    final total = context.read<LearningBloc>().questionsFor(courseId).length;
    return MedicalScreen(title: 'wave.flashcardResults'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        Icon(Icons.style_outlined,
            size: AppSpacing.xxxl, color: context.colors.primary),
        SizedBox(height: AppSpacing.md),
        MedicalHeading(scores.isEmpty ? '—' : '${scores.last} / $total'),
        Text('wave.cardsRemembered'.tr()),
      ])),
      AppButton(
          label: 'wave.retry'.tr(),
          onPressed: () => context.pushReplacementNamed('flashcardStudy',
              pathParameters: {'id': courseId})),
      AppButton(
          label: 'wave.allDecks'.tr(),
          variant: ButtonVariant.outline,
          onPressed: () => context.pushNamed('flashcards')),
    ]);
  }
}
