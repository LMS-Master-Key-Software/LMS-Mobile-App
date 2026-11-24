import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/lecture_ask_cubit.dart';
import '../../domain/repositories/academy_repositories.dart';
import '../../../auth/presentation/providers/session_bloc.dart';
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

/// Lecture asks, as the client signed them off: every candidate sees every
/// ask on the lecture and can add one at the bottom.
///
/// Reads `GET /v1/lectures/{lecture}/asks` 20 at a time, newest first, and
/// appends the next page on demand. Submitting posts
/// `POST /v1/lectures/{lecture}/asks`; a rejection — validation, or the
/// 10-per-minute rate limit — is reported in the server's own words instead of
/// pretending the ask was sent.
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

  void _loadMore() {
    if (!mounted) return;
    unawaited(context.read<LectureAskCubit>().loadMore(widget.lectureId));
  }

  Future<void> _submit() async {
    final body = _controller.text.trim();
    if (body.isEmpty) {
      showGlobalToast(message: 'dental.required'.tr(), status: 'error');
      return;
    }
    if (body.length > LectureAskRepository.maxBodyLength) {
      showGlobalToast(
        message: 'dental.askTooLong'
            .tr(args: ['${LectureAskRepository.maxBodyLength}']),
        status: 'error',
      );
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
    // A rate-limited or otherwise rejected post owns its own destination for
    // the terminal account states; anything inline is shown as a toast.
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
    // The payload carries no `is_mine`, so ownership is decided here against
    // the signed-in candidate's id from `GET /v1/me`.
    final userId = context.watch<SessionBloc>().state.userOrNull?.id;

    return MedicalScreen(
      title: 'dental.lectureAsk'.tr(),
      onRefresh: () async => _load(),
      children: [
        Row(
          children: [
            Expanded(child: MedicalHeading('dental.questionsHeading'.tr())),
            if (state.total > 0)
              Text(
                '${state.total} ${'dental.questions'.tr()}',
                style: context.textTheme.bodySmall
                    ?.copyWith(color: context.colors.onSurfaceVariant),
              ),
          ],
        ),
        const MockModeBanner(),
        academyState<List<LectureQuestionDto>>(
          state.asks,
          onRetry: _load,
          success: (asks) => asks.isEmpty
              ? MedicalEmpty(
                  key: const Key('lecture-ask-empty'),
                  icon: Icons.question_answer_outlined,
                  title: 'dental.noQuestions'.tr(),
                  message: 'dental.askEmptyHintReadOnly'.tr(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, ask) in asks.indexed)
                      StaggeredEntrance(
                        index: index,
                        child: _QuestionCard(
                          question: ask,
                          isMine: ask.isAuthoredBy(userId),
                        ),
                      ),
                    if (state.hasMore) ...[
                      SizedBox(height: AppSpacing.xs),
                      AppButton(
                        key: const Key('lecture-ask-load-more'),
                        label: 'dental.loadMore'.tr(),
                        variant: ButtonVariant.outline,
                        isFullWidth: true,
                        isLoading: state.loadingMore,
                        onPressed: state.loadingMore ? null : _loadMore,
                      ),
                    ],
                    // The loaded asks stay on screen: only the attempt to
                    // fetch the next page failed.
                    if (state.loadMoreFailure case final failure?) ...[
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        apiFailureCopy(failure).message,
                        style: context.textTheme.bodySmall
                            ?.copyWith(color: context.colors.error),
                      ),
                    ],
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

/// One ask, with an instructor reply underneath it when the payload carries
/// one.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question, this.isMine = false});

  final LectureQuestionDto question;

  /// Whether the signed-in candidate wrote this ask.
  final bool isMine;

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
                    isMine ? 'dental.yourQuestion'.tr() : question.authorName,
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
            // The delivered contract carries no reply, so nothing is promised
            // here when there is none: an "awaiting reply" line would claim a
            // reply is coming through a channel the endpoint does not model.
            if (answer != null) ...[
              SizedBox(height: AppSpacing.sm),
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
              // `max:2000` on the endpoint; the counter keeps the candidate
              // from writing a body the server would reject.
              maxLength: LectureAskRepository.maxBodyLength,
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
