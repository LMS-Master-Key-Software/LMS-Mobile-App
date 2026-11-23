import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/lecture_ask_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/academy_dto.dart';
import '../../../../services/api/api_runtime.dart';
import 'academy_shared.dart';

Future<void> _saveLocalReport(
    BuildContext context, bool Function(String reason) save) async {
  final reason = await showModalBottomSheet<String>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          MedicalHeading('dental.reportContent'.tr()),
          Text('dental.reportLocalOnly'.tr()),
          for (final option in ['spam', 'inappropriate', 'other'])
            AppListTile(
              title: 'dental.report_$option'.tr(),
              onTap: () => Navigator.pop(sheetContext, option),
            ),
        ]),
      ),
    ),
  );
  if (!context.mounted || reason == null) return;
  final saved = save(reason);
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          (saved ? 'dental.reportSavedLocally' : 'dental.questionUnavailable')
              .tr())));
}

class DentalAskScreen extends StatelessWidget {
  const DentalAskScreen(
      {super.key, required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return LectureAskView(lectureId: lectureId);
    }
    final module = DentalCatalog.module(moduleId);
    if (module == null || DentalCatalog.lecture(moduleId, lectureId) == null) {
      return MedicalScreen(
          title: 'dental.lectureAsk'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final posts = context.watch<CandidateCubit>().state.asks[lectureId] ?? [];
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: 'dental.lectureAsk'.tr(), children: [
          Text('dental.localDiscussionNotice'.tr()),
          AppButton(
              label: 'dental.askQuestion'.tr(),
              onPressed: () => context.pushNamed('dentalAskCompose',
                  pathParameters: {'module': moduleId, 'lecture': lectureId})),
          if (posts.where((post) => post.parentId == null).isEmpty)
            MedicalEmpty(
                icon: Icons.question_answer_outlined,
                title: 'dental.noQuestions'.tr(),
                message: 'dental.askEmptyHint'.tr()),
          for (final (index, post)
              in posts.where((item) => item.parentId == null).indexed)
            StaggeredEntrance(
                index: index,
                child: PressableScale(
                    child: MedicalPanel(
                        child: AppListTile(
                            title: post.text,
                            subtitle: post.pending
                                ? 'dental.moderationPending'.tr()
                                : 'dental.sampleDiscussion'.tr(),
                            leading: const Icon(Icons.forum_outlined),
                            onTap: () => context.pushNamed('dentalAskDetail',
                                    pathParameters: {
                                      'module': moduleId,
                                      'lecture': lectureId,
                                      'post': post.id
                                    }))))),
        ]));
  }
}

class DentalAskDetailScreen extends StatelessWidget {
  const DentalAskDetailScreen(
      {super.key,
      required this.moduleId,
      required this.lectureId,
      required this.postId});
  final String moduleId;
  final String lectureId;
  final String postId;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      // Replies are shown inline on the list, so a deep link to one question
      // lands on the thread that contains it rather than a dead end.
      return LectureAskView(lectureId: lectureId);
    }
    final module = DentalCatalog.module(moduleId);
    if (module == null || DentalCatalog.lecture(moduleId, lectureId) == null) {
      return MedicalScreen(
          title: 'dental.questionDetails'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final candidate = context.watch<CandidateCubit>().state;
    final posts = candidate.asks[lectureId] ?? [];
    final post = posts.where((item) => item.id == postId).firstOrNull;
    final reported =
        candidate.reportedPosts.containsKey('ask:$lectureId:$postId');
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: 'dental.questionDetails'.tr(), children: [
          if (post == null)
            MedicalEmpty(
                icon: Icons.error_outline,
                title: 'dental.questionUnavailable'.tr(),
                message: 'dental.tryAgain'.tr())
          else ...[
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  MedicalHeading(post.text),
                  Text(post.pending
                      ? 'dental.moderationPending'.tr()
                      : 'dental.sampleDiscussion'.tr()),
                ])),
            MedicalHeading('dental.replies'.tr()),
            for (final (index, reply)
                in posts.where((item) => item.parentId == postId).indexed)
              StaggeredEntrance(
                  index: index,
                  child: MedicalPanel(
                      child: AppListTile(
                          title: reply.text,
                          // Replies are written by instructors only.
                          subtitle: reply.pending
                              ? 'dental.moderationPending'.tr()
                              : 'dental.instructorReply'.tr()))),
            if (posts.where((item) => item.parentId == postId).isEmpty)
              Text('dental.noReplies'.tr()),
            TextButton(
                onPressed: reported
                    ? null
                    : () => _saveLocalReport(
                        context,
                        (reason) => context
                            .read<CandidateCubit>()
                            .reportAsk(lectureId, postId, reason)),
                child: Text((reported
                        ? 'dental.reportSavedLocally'
                        : 'dental.reportContent')
                    .tr())),
          ],
        ]));
  }
}

class DentalAskComposeScreen extends StatefulWidget {
  const DentalAskComposeScreen(
      {super.key,
      required this.moduleId,
      required this.lectureId,
      this.replyTo});
  final String moduleId;
  final String lectureId;
  final String? replyTo;
  @override
  State<DentalAskComposeScreen> createState() => _DentalAskComposeScreenState();
}

class _DentalAskComposeScreenState extends State<DentalAskComposeScreen> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      // The composer lives under the list now; this route keeps working for
      // anything that still links to it.
      return LectureAskView(lectureId: widget.lectureId);
    }
    final module = DentalCatalog.module(widget.moduleId);
    if (module == null ||
        DentalCatalog.lecture(widget.moduleId, widget.lectureId) == null) {
      return MedicalScreen(
          title: 'dental.askQuestion'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(
            title: widget.replyTo == null
                ? 'dental.askQuestion'.tr()
                : 'dental.addReply'.tr(),
            children: [
              Text('dental.localDiscussionNotice'.tr()),
              TextField(
                  controller: controller,
                  maxLines: 6,
                  decoration: InputDecoration(
                      labelText: 'dental.yourMessage'.tr(),
                      border: const OutlineInputBorder())),
              AppButton(
                  label: 'dental.saveLocalQuestion'.tr(),
                  onPressed: () {
                    if (controller.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('dental.required'.tr())));
                      return;
                    }
                    final saved = context.read<CandidateCubit>().ask(
                        widget.lectureId, controller.text,
                        parentId: widget.replyTo);
                    if (saved) {
                      context.pop();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('dental.questionUnavailable'.tr())));
                    }
                  }),
            ]));
  }
}

/// Lecture Q&A, as the client signed it off: every candidate sees every
/// question and the instructor's reply, and can add a question at the bottom.
///
/// The endpoints are not delivered yet, so [LectureAskRepository] answers with
/// an empty list and this renders its empty state. Submitting reports the real
/// reason instead of faking a send — see `PendingLectureAskRepository`.
class LectureAskView extends StatefulWidget {
  const LectureAskView({super.key, required this.lectureId});

  final String lectureId;

  @override
  State<LectureAskView> createState() => _LectureAskViewState();
}

class _LectureAskViewState extends State<LectureAskView> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _load() {
    if (!mounted) return;
    unawaited(context.read<LectureAskCubit>().load(widget.lectureId));
  }

  Future<void> _submit() async {
    final body = _controller.text.trim();
    if (body.isEmpty) {
      showGlobalToast(message: 'dental.required'.tr(), status: 'error');
      return;
    }
    final cubit = context.read<LectureAskCubit>();
    final sent = await cubit.submit(widget.lectureId, body);
    if (!mounted) return;
    if (sent) {
      _controller.clear();
      showGlobalToast(message: 'dental.questionSubmitted'.tr());
      return;
    }
    // Not sent. Say why, in the server's own words where there are any.
    final failure = cubit.state.submitFailure;
    showGlobalToast(
      message: failure == null
          ? 'dental.questionUnavailable'.tr()
          : apiFailureCopy(failure).message,
      status: 'error',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<LectureAskCubit>();
    final state = cubit.state;

    return MedicalScreen(
      title: 'dental.lectureAsk'.tr(),
      onRefresh: () async => _load(),
      children: [
        MedicalHeading('dental.questionsHeading'.tr()),
        academyState<List<LectureQuestionDto>>(
          state.questions,
          onRetry: _load,
          success: (questions) => questions.isEmpty
              ? MedicalEmpty(
                  key: const Key('lecture-ask-empty'),
                  icon: Icons.question_answer_outlined,
                  title: 'dental.noQuestions'.tr(),
                  message: 'dental.askEmptyHintReadOnly'.tr(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, question) in questions.indexed)
                      StaggeredEntrance(
                        index: index,
                        child: _QuestionCard(question: question),
                      ),
                  ],
                ),
        ),
        SizedBox(height: AppSpacing.md),
        _AskComposer(
          controller: _controller,
          submitting: state.submitting,
          onSubmit: _submit,
        ),
      ],
    );
  }
}

/// One question with the instructor's reply underneath it.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question});

  final LectureQuestionDto question;

  @override
  Widget build(BuildContext context) {
    final answer = question.answer;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: MedicalPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.help_outline, color: context.colors.primary),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    question.isMine
                        ? 'dental.yourQuestion'.tr()
                        : question.authorName,
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ),
                if (question.askedAt case final asked?)
                  Text(
                    _day(context, asked),
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Text(question.body, style: context.textTheme.bodyLarge),
            SizedBox(height: AppSpacing.sm),
            if (answer == null)
              Row(
                children: [
                  Icon(Icons.schedule_outlined,
                      size: 16, color: context.colors.onSurfaceVariant),
                  SizedBox(width: AppSpacing.xs),
                  Text(
                    'dental.awaitingReply'.tr(),
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ],
              )
            else
              // The instructor reply is read-only: candidates never author one.
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHighest,
                  borderRadius: AppBorders.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.verified_outlined,
                            size: 16, color: context.appColors.success),
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            '${'dental.instructorReply'.tr()} · '
                            '${answer.authorName}',
                            style: context.textTheme.labelLarge?.copyWith(
                                color: context.appColors.success),
                          ),
                        ),
                        if (answer.answeredAt case final answered?)
                          Text(
                            _day(context, answered),
                            style: context.textTheme.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant),
                          ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(answer.body, style: context.textTheme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _day(BuildContext context, DateTime value) =>
      DateFormat.yMMMd(context.locale.toString()).format(value.toLocal());
}

/// The submit-a-question field, pinned under the list.
class _AskComposer extends StatelessWidget {
  const _AskComposer({
    required this.controller,
    required this.submitting,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool submitting;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) => MedicalPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MedicalHeading('dental.askQuestion'.tr()),
            SizedBox(height: AppSpacing.sm),
            AppTextArea(
              key: const Key('lecture-ask-input'),
              controller: controller,
              hint: 'dental.yourQuestion'.tr(),
              enabled: !submitting,
              minLines: 2,
              maxLines: 5,
            ),
            SizedBox(height: AppSpacing.sm),
            AppButton(
              key: const Key('lecture-ask-submit'),
              label: 'dental.submit'.tr(),
              isFullWidth: true,
              isLoading: submitting,
              onPressed: submitting ? null : () => unawaited(onSubmit()),
            ),
          ],
        ),
      );
}
