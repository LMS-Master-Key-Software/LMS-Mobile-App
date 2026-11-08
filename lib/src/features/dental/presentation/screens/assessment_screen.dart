import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../config/delivered_features.dart';
import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/assessment_cubit.dart';
import 'academy_shared.dart';

/// One screen for the lecture quiz, the module exam and the level final exam —
/// they share a contract and differ only by [scope].
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.scope,
    required this.id,
  });

  final AssessmentScope scope;
  final String id;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  String get _title => switch (widget.scope) {
        AssessmentScope.lecture => 'dental.lectureQuizTitle'.tr(),
        AssessmentScope.module => 'dental.moduleExam'.tr(),
        AssessmentScope.level => 'dental.levelFinalExam'.tr(),
      };

  void _load() =>
      context.read<AssessmentCubit>().loadEligibility(widget.scope, widget.id);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AssessmentCubit>();
    final state = cubit.state;

    if (state.result case RequestSuccess(:final data)) {
      return _ResultView(
        title: _title,
        result: data,
        onRetake: () {
          cubit.reset();
          _load();
        },
      );
    }

    if (state.questions case RequestSuccess(:final data)) {
      return _QuestionsView(
        title: _title,
        questions: data,
        answers: state.answers,
        submitting: state.submitting,
        canSubmit: state.canSubmit,
        onAnswer: cubit.answer,
        onSubmit: () => unawaited(cubit.submit(widget.scope, widget.id)),
      );
    }

    if (state.questions case RequestFailure(:final failure)) {
      return MedicalScreen(
        title: _title,
        children: [AcademyError(failure: failure, onRetry: _load)],
      );
    }

    return MedicalScreen(
      title: _title,
      onRefresh: () async => _load(),
      children: [
        const MockModeBanner(),
        academyState<AssessmentEligibilityDto>(
          state.eligibility,
          onRetry: _load,
          success: (eligibility) => _EligibilityView(
            eligibility: eligibility,
            busy: state.questions is RequestLoading,
            onStart: () => unawaited(cubit.start(widget.scope, widget.id)),
          ),
        ),
      ],
    );
  }
}

class _EligibilityView extends StatelessWidget {
  const _EligibilityView({
    required this.eligibility,
    required this.busy,
    required this.onStart,
  });

  final AssessmentEligibilityDto eligibility;
  final bool busy;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final blocked = !eligibility.eligible || !eligibility.hasAttemptsLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MedicalPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eligibility.questionCount != null)
                _Fact(
                  label: 'dental.examQuestions'.tr(),
                  value: '${eligibility.questionCount}',
                ),
              if (eligibility.passScore != null)
                _Fact(
                  label: 'dental.examPassScore'.tr(),
                  value: '${eligibility.passScore}%',
                ),
              _Fact(
                label: 'dental.examAttempts'.tr(),
                value: eligibility.attemptsAllowed == null
                    ? '${eligibility.attemptsUsed}'
                    : '${eligibility.attemptsUsed} / '
                        '${eligibility.attemptsAllowed}',
              ),
              if (eligibility.timeLimitMinutes != null)
                _Fact(
                  label: 'dental.examTimeLimit'.tr(),
                  value: '${eligibility.timeLimitMinutes} '
                      '${'dental.examMinutes'.tr()}',
                ),
            ],
          ),
        ),
        if (eligibility.lastResult case final last?) ...[
          SizedBox(height: AppSpacing.md),
          MedicalPanel(
            child: Row(
              children: [
                Expanded(
                  child: Text('dental.lastAttempt'.tr(),
                      style: context.textTheme.bodyMedium),
                ),
                AcademyBadge(
                  label: last.passed
                      ? 'dental.examPassed'.tr()
                      : 'dental.examFailed'.tr(),
                  tone: last.passed
                      ? context.appColors.success
                      : context.colors.error,
                ),
                SizedBox(width: AppSpacing.sm),
                Text('${last.score}/${last.total}',
                    style: context.textTheme.titleSmall),
              ],
            ),
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        if (blocked)
          MedicalEmpty(
            icon: Icons.lock_clock_outlined,
            title: 'dental.examNotEligible'.tr(),
            message: eligibility.reason ?? 'dental.examNotEligible'.tr(),
          )
        else
          AppButton(
            label: 'dental.startExam'.tr(),
            isLoading: busy,
            onPressed: busy ? null : onStart,
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
            Text(value, style: context.textTheme.titleSmall),
          ],
        ),
      );
}

class _QuestionsView extends StatelessWidget {
  const _QuestionsView({
    required this.title,
    required this.questions,
    required this.answers,
    required this.submitting,
    required this.canSubmit,
    required this.onAnswer,
    required this.onSubmit,
  });

  final String title;
  final List<AssessmentQuestionDto> questions;
  final Map<String, String> answers;
  final bool submitting;
  final bool canSubmit;
  final void Function(String questionId, String optionId) onAnswer;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return MedicalScreen(
      title: title,
      bottom: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: AppButton(
            label: 'dental.submitExam'.tr(),
            isLoading: submitting,
            onPressed: canSubmit && !submitting ? onSubmit : null,
          ),
        ),
      ),
      children: [
        for (var index = 0; index < questions.length; index++)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: MedicalPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${index + 1}. ${questions[index].prompt}',
                      style: context.textTheme.titleSmall),
                  SizedBox(height: AppSpacing.sm),
                  for (final option in questions[index].options)
                    AppRadio<String>(
                      value: option.id,
                      groupValue: answers[questions[index].id],
                      label: option.label,
                      onChanged: (value) {
                        if (value != null) {
                          onAnswer(questions[index].id, value);
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.title,
    required this.result,
    required this.onRetake,
  });

  final String title;
  final AssessmentResultDto result;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final passed = result.passed;
    return MedicalScreen(
      title: title,
      children: [
        MedicalPanel(
          child: Column(
            children: [
              Icon(
                passed ? Icons.verified_outlined : Icons.replay_outlined,
                size: AppSpacing.xxxl,
                color:
                    passed ? context.appColors.success : context.colors.error,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                passed ? 'dental.examPassed'.tr() : 'dental.examFailed'.tr(),
                style: context.textTheme.titleLarge,
              ),
              SizedBox(height: AppSpacing.xs),
              Text('${'dental.examScore'.tr()}: '
                  '${result.score}/${result.total}'),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md),
        if (result.certificateId != null &&
            DeliveredFeatures.undeliveredVisible)
          AppButton(
            label: 'dental.viewCertificate'.tr(),
            variant: ButtonVariant.outline,
            onPressed: () => context.pushNamed('certificates'),
          ),
        if (result.answers.isNotEmpty) ...[
          SizedBox(height: AppSpacing.md),
          MedicalHeading('dental.reviewAnswers'.tr()),
          for (final answer in result.answers)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: MedicalPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          answer.correct
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          color: answer.correct
                              ? context.appColors.success
                              : context.colors.error,
                          size: 18,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            answer.prompt ?? answer.questionId,
                            style: context.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    if (answer.explanation != null) ...[
                      SizedBox(height: AppSpacing.xs),
                      Text(answer.explanation!,
                          style: context.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
        ],
        SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'status.retry'.tr(),
          variant: ButtonVariant.outline,
          onPressed: onRetake,
        ),
      ],
    );
  }
}
