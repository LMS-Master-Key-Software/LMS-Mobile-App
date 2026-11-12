import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../learning/presentation/widgets/medical_ui.dart';
import '../../domain/entities/assessment_review.dart';
import '../bloc/assessment_review_cubit.dart';
import '../widgets/assessment_error_view.dart';

class AssessmentReviewScreen extends StatefulWidget {
  const AssessmentReviewScreen({
    super.key,
    required this.assessmentId,
    required this.attemptId,
  });

  final String assessmentId;
  final String attemptId;

  @override
  State<AssessmentReviewScreen> createState() => _AssessmentReviewScreenState();
}

class _AssessmentReviewScreenState extends State<AssessmentReviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AssessmentReviewCubit>().load(widget.attemptId));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentReviewCubit>().state;
    return MedicalScreen(
      title: 'dental.reviewAnswers'.tr(),
      children: [
        switch (state) {
          RequestInitial() ||
          RequestLoading() =>
            const MedicalListSkeleton(items: 3),
          RequestFailure(:final failure) => AssessmentErrorView(
              failure: failure,
              onRetry: () => unawaited(
                context.read<AssessmentReviewCubit>().load(widget.attemptId),
              ),
            ),
          RequestSuccess(:final data) => _ReviewBody(review: data),
        },
      ],
    );
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({required this.review});

  final AssessmentReview review;

  @override
  Widget build(BuildContext context) {
    if (review.questions.isEmpty) {
      return MedicalEmpty(
        icon: Icons.visibility_off_outlined,
        title: 'assessment.reviewUnavailable'.tr(),
        message: 'assessment.reviewLocked'.tr(),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < review.questions.length; index++)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: _ReviewQuestionCard(
              index: index,
              question: review.questions[index],
            ),
          ),
      ],
    );
  }
}

class _ReviewQuestionCard extends StatelessWidget {
  const _ReviewQuestionCard({required this.index, required this.question});

  final int index;
  final AssessmentReviewQuestion question;

  @override
  Widget build(BuildContext context) {
    final color =
        question.isCorrect ? context.appColors.success : context.colors.error;
    return MedicalPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                question.isCorrect
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                color: color,
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '${index + 1}. ${question.prompt}',
                  style: context.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          if (question.options.isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm),
            for (final option in question.options)
              _ReviewOptionRow(
                label: option.label,
                selected: question.selectedOptionIds.contains(option.id),
                correct: question.correctOptionIds.contains(option.id) ||
                    option.isCorrect,
              ),
          ] else ...[
            SizedBox(height: AppSpacing.sm),
            _ReviewIdRow(
              label: 'assessment.selectedAnswer'.tr(),
              ids: question.selectedOptionIds,
            ),
            _ReviewIdRow(
              label: 'assessment.correctAnswer'.tr(),
              ids: question.correctOptionIds,
            ),
          ],
          if (question.explanation != null &&
              question.explanation!.trim().isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm),
            Text(
              question.explanation!,
              style: context.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewOptionRow extends StatelessWidget {
  const _ReviewOptionRow({
    required this.label,
    required this.selected,
    required this.correct,
  });

  final String label;
  final bool selected;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? context.appColors.success
        : selected
            ? context.colors.error
            : context.colors.outline;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            correct
                ? Icons.check_circle_outline
                : selected
                    ? Icons.cancel_outlined
                    : Icons.circle_outlined,
            size: AppSpacing.md,
            color: color,
          ),
          SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
          if (selected)
            Text(
              'assessment.yourAnswer'.tr(),
              style: context.textTheme.labelSmall?.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}

class _ReviewIdRow extends StatelessWidget {
  const _ReviewIdRow({required this.label, required this.ids});

  final String label;
  final List<int> ids;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: AppSpacing.xs),
        child: Text(
          '$label: ${ids.isEmpty ? '—' : ids.join(', ')}',
          style: context.textTheme.bodySmall,
        ),
      );
}
