import 'dart:math' as math;

import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../../domain/dental_questions.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../../services/api/api_dto.dart';

class DentalQuizScreen extends StatefulWidget {
  const DentalQuizScreen(
      {super.key, required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;
  @override
  State<DentalQuizScreen> createState() => _DentalQuizScreenState();
}

class _DentalQuizScreenState extends State<DentalQuizScreen> {
  int current = 0;
  final Map<int, int> answers = {};
  bool started = false;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalQuiz(
          courseId: widget.moduleId, lectureId: widget.lectureId);
    }
    final module = DentalCatalog.module(widget.moduleId);
    final lecture = DentalCatalog.lecture(widget.moduleId, widget.lectureId);
    if (module == null || lecture == null) {
      return MedicalScreen(
          title: 'dental.lectureQuiz'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final questions = DentalQuestions.forLecture(widget.lectureId);
    final attempts =
        context.watch<CandidateCubit>().state.quizAttempts[widget.lectureId] ??
            [];
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: 'dental.lectureQuiz'.tr(), children: [
          if (!started) ...[
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  MedicalHeading(lecture.title),
                  Text('dental.quizDemoNotice'.tr()),
                  Text('${questions.length} ${'dental.questions'.tr()}'),
                  Text(
                      '${'dental.demoPassMark'.tr()}: ${DentalQuestions.demoPassMark} / ${questions.length}'),
                ])),
            AppButton(
                label: 'dental.startQuiz'.tr(),
                onPressed: () => setState(() => started = true)),
            MedicalHeading('dental.attemptHistory'.tr()),
            if (attempts.isEmpty) Text('dental.noAttempts'.tr()),
            for (final (index, score) in attempts.indexed)
              MedicalPanel(
                  child: AppListTile(
                      title: '${'dental.attempt'.tr()} ${index + 1}',
                      subtitle: '$score / ${questions.length}')),
          ] else ...[
            Text('${current + 1} / ${questions.length}',
                style: context.textTheme.titleMedium),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var index = 0; index < questions.length; index++)
                  AppChip(
                    key: Key('quiz-question-${index + 1}'),
                    label: '${index + 1}',
                    selected: current == index,
                    avatar: answers.containsKey(index)
                        ? Icon(Icons.check,
                            size: AppSpacing.md,
                            color: context.appColors.success)
                        : null,
                    onSelected: (_) => setState(() => current = index),
                  ),
              ],
            ),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              switchInCurve: AppCurves.decelerate,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: MedicalPanel(
                key: ValueKey('quiz-prompt-$current'),
                child: MedicalHeading(questions[current].prompt),
              ),
            ),
            for (final (index, option) in questions[current].options.indexed)
              StaggeredEntrance(
                key: ValueKey('quiz-$current-$index'),
                index: index,
                child: _AnswerOption(
                  label: option,
                  selected: answers[current] == index,
                  onTap: () => setState(() => answers[current] = index),
                ),
              ),
            Row(children: [
              if (current > 0)
                Expanded(
                    child: AppButton(
                        label: 'mvp.previous'.tr(),
                        variant: ButtonVariant.outline,
                        onPressed: () => setState(() => current--))),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                  child: AppButton(
                      label: current == questions.length - 1
                          ? 'dental.submit'.tr()
                          : 'mvp.next'.tr(),
                      onPressed: () async {
                        if (current < questions.length - 1) {
                          setState(() => current++);
                          return;
                        }
                        if (answers.length < questions.length) {
                          final firstUnanswered = List<int>.generate(
                                  questions.length, (index) => index)
                              .firstWhere(
                                  (index) => !answers.containsKey(index));
                          setState(() => current = firstUnanswered);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('dental.unansweredWarning'.tr())));
                          return;
                        }
                        final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                                    title: Text('dental.submitQuiz'.tr()),
                                    content: Text('dental.submitConfirm'.tr()),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(
                                              dialogContext, false),
                                          child: Text('dental.cancel'.tr())),
                                      TextButton(
                                          onPressed: () => Navigator.pop(
                                              dialogContext, true),
                                          child: Text('dental.submit'.tr())),
                                    ]));
                        if (!context.mounted || confirmed != true) return;
                        final list = List<int>.generate(
                            questions.length, (index) => answers[index]!);
                        context
                            .read<CandidateCubit>()
                            .submitQuiz(widget.lectureId, list);
                        context.pushReplacementNamed('dentalQuizResult',
                            pathParameters: {
                              'module': widget.moduleId,
                              'lecture': widget.lectureId
                            });
                      })),
            ]),
          ],
        ]));
  }
}

class DentalQuizResultScreen extends StatelessWidget {
  const DentalQuizResultScreen(
      {super.key, required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalQuizResult(courseId: moduleId, lectureId: lectureId);
    }
    final module = DentalCatalog.module(moduleId);
    if (module == null || DentalCatalog.lecture(moduleId, lectureId) == null) {
      return MedicalScreen(
          title: 'dental.results'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final state = context.watch<CandidateCubit>().state;
    final attempts = state.quizAttempts[lectureId] ?? [];
    final questions = DentalQuestions.forLecture(lectureId);
    final score = attempts.isEmpty ? null : attempts.last;
    final savedAnswers = state.quizAnswers[lectureId];
    final canReview = savedAnswers != null &&
        savedAnswers.length == questions.length &&
        questions.indexed.every((entry) =>
            savedAnswers[entry.$1] >= 0 &&
            savedAnswers[entry.$1] < entry.$2.options.length);
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: 'dental.results'.tr(), children: [
          _QuizResultSummary(
            passed: score != null && score >= DentalQuestions.demoPassMark,
            scoreLabel: score == null
                ? 'dental.noAttempts'.tr()
                : '$score / ${questions.length}',
            message: score == null
                ? 'dental.noAttempts'.tr()
                : score >= DentalQuestions.demoPassMark
                    ? 'dental.demoPass'.tr()
                    : 'dental.demoFail'.tr(),
          ),
          if (score != null) ...[
            MedicalHeading('dental.answerReview'.tr()),
            if (!canReview)
              MedicalEmpty(
                  icon: Icons.info_outline,
                  title: 'dental.answerReviewUnavailable'.tr(),
                  message: 'dental.tryAgain'.tr()),
            if (canReview)
              for (final (index, question) in questions.indexed)
                MedicalPanel(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      MedicalHeading(question.prompt),
                      Text(
                          '${'dental.yourAnswer'.tr()}: ${question.options[savedAnswers[index]]}'),
                      Text(
                          '${'dental.correctAnswer'.tr()}: ${question.options[question.correct]}'),
                      Text(question.explanation),
                    ])),
          ],
          AppButton(
              label: 'dental.retry'.tr(),
              onPressed: () => context.pushReplacementNamed('dentalQuiz',
                  pathParameters: {'module': moduleId, 'lecture': lectureId})),
        ]));
  }
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return PressableScale(
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : AppDurations.fast,
        curve: AppCurves.smooth,
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryContainer.withValues(alpha: 0.45)
              : colors.surfaceContainerLowest,
          borderRadius: AppBorders.card,
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: AppListTile(
            title: label,
            leading: Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? colors.primary : colors.outline,
            ),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
          ),
        ),
      ),
    );
  }
}

class _QuizResultSummary extends StatefulWidget {
  const _QuizResultSummary({
    required this.passed,
    required this.scoreLabel,
    required this.message,
  });

  final bool passed;
  final String scoreLabel;
  final String message;

  @override
  State<_QuizResultSummary> createState() => _QuizResultSummaryState();
}

class _QuizResultSummaryState extends State<_QuizResultSummary>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    if (widget.passed) _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.passed &&
        MediaQuery.disableAnimationsOf(context) &&
        _controller.value == 0) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appColors = context.appColors;
    return MedicalPanel(
      child: Column(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = Curves.easeOutCubic.transform(_controller.value);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    if (widget.passed)
                      CustomPaint(
                        size: const Size.square(96),
                        painter: _ConfettiPainter(
                          progress: _controller.value,
                          gold: appColors.gold,
                          burgundy: appColors.burgundy,
                        ),
                      ),
                    Transform.scale(
                      scale: 0.72 + t * 0.28,
                      child: Opacity(opacity: t.clamp(0, 1), child: child),
                    ),
                  ],
                );
              },
              child: Icon(
                widget.passed
                    ? Icons.check_rounded
                    : Icons.info_outline_rounded,
                color: widget.passed ? appColors.gold : colors.primary,
                size: 56,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          MedicalHeading(widget.scoreLabel),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: widget.passed
                ? TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.gold,
    required this.burgundy,
  });

  final double progress;
  final Color gold;
  final Color burgundy;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final paint = Paint()..strokeCap = StrokeCap.round;
    const count = 14;
    for (var i = 0; i < count; i++) {
      final angle = (math.pi * 2 / count) * i - math.pi / 2;
      final distance = 16 + 36 * Curves.easeOutCubic.transform(progress);
      final start = center + Offset(math.cos(angle) * 24, math.sin(angle) * 24);
      final end = center +
          Offset(math.cos(angle) * distance, math.sin(angle) * distance);
      paint
        ..color = (i.isEven ? gold : burgundy).withValues(
          alpha: (1 - progress).clamp(0, 1) * 0.85,
        )
        ..strokeWidth = 2.2;
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _RemoteDentalQuiz extends StatefulWidget {
  const _RemoteDentalQuiz({required this.courseId, required this.lectureId});
  final String courseId;
  final String lectureId;

  @override
  State<_RemoteDentalQuiz> createState() => _RemoteDentalQuizState();
}

class _RemoteDentalQuizState extends State<_RemoteDentalQuiz> {
  int current = 0;
  final Map<String, String> answers = {};
  bool submitting = false;

  String get key =>
      CandidateApiCubit.lectureKey(widget.courseId, widget.lectureId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<CandidateApiCubit>()
            .loadQuiz(widget.courseId, widget.lectureId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.quizzes[key];
    return MedicalScreen(title: 'dental.lectureQuiz'.tr(), children: [
      switch (request) {
        null ||
        RequestInitial() ||
        RequestLoading() =>
          const MedicalListSkeleton(items: 4),
        RequestFailure(:final failure) => _RemoteQuizFailure(
            failure: failure,
            retry: () => context
                .read<CandidateApiCubit>()
                .loadQuiz(widget.courseId, widget.lectureId),
          ),
        RequestSuccess(:final data) when data.items.isEmpty => MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'dental.noAttempts'.tr(),
            message: 'dental.quizUnavailable'.tr(),
          ),
        RequestSuccess(:final data) => _quizContent(data.items),
      },
    ]);
  }

  Widget _quizContent(List<ApiQuizQuestionDto> questions) {
    if (current >= questions.length) current = questions.length - 1;
    final question = questions[current];
    final canSubmit = answers.length == questions.length &&
        questions.every((item) =>
            answers.containsKey(item.id) &&
            item.options.any((option) => option.id == answers[item.id]));
    return Column(children: [
      Text('dental.serverQuizNotice'.tr()),
      Text('${current + 1} / ${questions.length}',
          style: context.textTheme.titleMedium),
      AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        switchInCurve: AppCurves.decelerate,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: MedicalPanel(
          key: ValueKey('remote-quiz-prompt-$current'),
          child: MedicalHeading(question.prompt),
        ),
      ),
      for (final (index, option) in question.options.indexed)
        StaggeredEntrance(
          key: ValueKey('remote-quiz-$current-${option.id}'),
          index: index,
          child: PressableScale(
            child: MedicalPanel(
                child: AppListTile(
              title: option.label,
              leading: Icon(
                  answers[question.id] == option.id
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: context.colors.primary),
              onTap: option.id == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      setState(() => answers[question.id] = option.id!);
                    },
            )),
          ),
        ),
      if (question.options.any((option) => option.id == null))
        MedicalPanel(child: Text('dental.quizOptionIdsMissing'.tr())),
      Row(children: [
        if (current > 0)
          Expanded(
              child: AppButton(
                  label: 'mvp.previous'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () => setState(() => current--))),
        SizedBox(width: AppSpacing.sm),
        Expanded(
            child: AppButton(
                label: current < questions.length - 1
                    ? 'mvp.next'.tr()
                    : 'dental.submit'.tr(),
                isLoading: submitting,
                onPressed: submitting
                    ? null
                    : current < questions.length - 1
                        ? () => setState(() => current++)
                        : canSubmit
                            ? () => _submit()
                            : null)),
      ]),
    ]);
  }

  Future<void> _submit() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: Text('dental.submitQuiz'.tr()),
              content: Text('dental.submitConfirm'.tr()),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text('dental.cancel'.tr())),
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text('dental.submit'.tr())),
              ],
            ));
    if (!mounted || confirmed != true) return;
    setState(() => submitting = true);
    try {
      await context
          .read<CandidateApiCubit>()
          .submitQuiz(widget.courseId, widget.lectureId, answers);
      if (!mounted) return;
      final result = context.read<CandidateApiCubit>().state.quizResults[key];
      if (result case RequestSuccess()) {
        context.pushReplacementNamed('dentalQuizResult', pathParameters: {
          'module': widget.courseId,
          'lecture': widget.lectureId,
        });
      } else if (result case RequestFailure(:final failure)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }
}

class _RemoteDentalQuizResult extends StatelessWidget {
  const _RemoteDentalQuizResult(
      {required this.courseId, required this.lectureId});
  final String courseId;
  final String lectureId;

  @override
  Widget build(BuildContext context) {
    final key = CandidateApiCubit.lectureKey(courseId, lectureId);
    final result = context.watch<CandidateApiCubit>().state.quizResults[key];
    return MedicalScreen(title: 'dental.results'.tr(), children: [
      switch (result) {
        null || RequestInitial() => MedicalEmpty(
            icon: Icons.quiz_outlined,
            title: 'dental.noAttempts'.tr(),
            message: 'dental.resultUnavailable'.tr(),
          ),
        RequestLoading() => const MedicalListSkeleton(items: 2),
        RequestFailure(:final failure) => _RemoteQuizFailure(
            failure: failure,
            retry: () =>
                context.read<CandidateApiCubit>().loadQuiz(courseId, lectureId),
          ),
        RequestSuccess(:final data) => MedicalPanel(
            child: Column(children: [
              Icon(
                  data.passed ? Icons.check_circle_outline : Icons.info_outline,
                  color: context.colors.primary,
                  size: AppSpacing.xxxl),
              MedicalHeading('${data.score} / ${data.total}'),
              Text(data.passed
                  ? 'dental.serverQuizPassed'.tr()
                  : 'dental.serverQuizNotPassed'.tr()),
              Text('${'dental.attempt'.tr()}: ${data.attemptId}'),
            ]),
          ),
      },
      AppButton(
          label: 'dental.retry'.tr(),
          onPressed: () => context.pushReplacementNamed('dentalQuiz',
              pathParameters: {'module': courseId, 'lecture': lectureId})),
    ]);
  }
}

class _RemoteQuizFailure extends StatelessWidget {
  const _RemoteQuizFailure({required this.failure, required this.retry});
  final Failure failure;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => MedicalEmpty(
        icon: failure is ForbiddenFailure
            ? Icons.lock_outline
            : Icons.cloud_off_outlined,
        title: failure is ForbiddenFailure
            ? 'status.forbidden'.tr()
            : 'status.server'.tr(),
        message: failure.message,
        action: AppButton(label: 'status.retry'.tr(), onPressed: retry),
      );
}
