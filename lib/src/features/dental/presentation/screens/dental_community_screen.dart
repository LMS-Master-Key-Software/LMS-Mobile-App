import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../domain/dental_catalog.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../../services/api/api_dto.dart';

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
      return _RemoteDiscussionScreen(courseId: moduleId, lectureId: lectureId);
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
      return _RemoteDiscussionDetail(
          courseId: moduleId, lectureId: lectureId, postId: postId);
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
                          subtitle: reply.pending
                              ? 'dental.moderationPending'.tr()
                              : 'dental.sampleDiscussion'.tr()))),
            if (posts.where((item) => item.parentId == postId).isEmpty)
              Text('dental.noReplies'.tr()),
            AppButton(
                label: 'dental.addReply'.tr(),
                onPressed: () => context.pushNamed('dentalAskCompose',
                    pathParameters: {'module': moduleId, 'lecture': lectureId},
                    queryParameters: {'reply': postId})),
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
      return _RemoteDiscussionCompose(
          courseId: widget.moduleId,
          lectureId: widget.lectureId,
          parentId: widget.replyTo);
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

class DentalConversationScreen extends StatefulWidget {
  const DentalConversationScreen({super.key, required this.moduleId});
  final String moduleId;
  @override
  State<DentalConversationScreen> createState() =>
      _DentalConversationScreenState();
}

class _DentalConversationScreenState extends State<DentalConversationScreen> {
  final controller = TextEditingController();
  String? replyTo;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDiscussionScreen(courseId: widget.moduleId);
    }
    final module = DentalCatalog.module(widget.moduleId);
    if (module == null) {
      return MedicalScreen(
          title: 'dental.courseConversation'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final candidate = context.watch<CandidateCubit>().state;
    final posts = candidate.conversations[widget.moduleId] ?? [];
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child:
            MedicalScreen(title: 'dental.courseConversation'.tr(), children: [
          Text('dental.localDiscussionNotice'.tr()),
          if (posts.isEmpty)
            MedicalEmpty(
                icon: Icons.forum_outlined,
                title: 'dental.noMessages'.tr(),
                message: 'dental.conversationEmptyHint'.tr()),
          for (final post in posts)
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  if (post.parentId != null)
                    Text('↳ ${'dental.reply'.tr()}',
                        style: context.textTheme.bodySmall),
                  Text(post.text),
                  Text(
                      post.pending
                          ? 'dental.moderationPending'.tr()
                          : 'dental.sampleDiscussion'.tr(),
                      style: context.textTheme.bodySmall),
                  Row(children: [
                    TextButton(
                        onPressed: () => setState(() => replyTo = post.id),
                        child: Text('dental.reply'.tr())),
                    TextButton(
                        onPressed: candidate.reportedPosts.containsKey(
                                'course:${widget.moduleId}:${post.id}')
                            ? null
                            : () => _saveLocalReport(
                                context,
                                (reason) => context
                                    .read<CandidateCubit>()
                                    .reportCourseMessage(
                                        widget.moduleId, post.id, reason)),
                        child: Text((candidate.reportedPosts.containsKey(
                                    'course:${widget.moduleId}:${post.id}')
                                ? 'dental.reportSavedLocally'
                                : 'dental.reportContent')
                            .tr())),
                  ]),
                ])),
          if (replyTo != null)
            MedicalPanel(
                child: Row(children: [
              Expanded(child: Text('dental.replying'.tr())),
              AppIconButton(
                  icon: Icons.close,
                  tooltip: 'mvp.cancel'.tr(),
                  onPressed: () => setState(() => replyTo = null)),
            ])),
          TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                  labelText: 'dental.yourMessage'.tr(),
                  border: const OutlineInputBorder())),
          AppButton(
              label: 'dental.saveLocalMessage'.tr(),
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('dental.required'.tr())));
                  return;
                }
                final saved = context.read<CandidateCubit>().message(
                    widget.moduleId, controller.text,
                    parentId: replyTo);
                if (saved) {
                  controller.clear();
                  setState(() => replyTo = null);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('dental.questionUnavailable'.tr())));
                }
              }),
        ]));
  }
}

class _RemoteDiscussionScreen extends StatefulWidget {
  const _RemoteDiscussionScreen({required this.courseId, this.lectureId});
  final String courseId;
  final String? lectureId;

  @override
  State<_RemoteDiscussionScreen> createState() =>
      _RemoteDiscussionScreenState();
}

class _RemoteDiscussionScreenState extends State<_RemoteDiscussionScreen> {
  final controller = TextEditingController();
  bool sending = false;
  bool sent = false;

  String get key =>
      CandidateApiCubit.discussionKey(widget.courseId, widget.lectureId);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (mounted) {
      context
          .read<CandidateApiCubit>()
          .loadDiscussion(widget.courseId, lectureId: widget.lectureId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.discussions[key];
    return MedicalScreen(
        title: widget.lectureId == null
            ? 'dental.courseConversation'.tr()
            : 'dental.lectureAsk'.tr(),
        children: [
          Text('dental.serverDiscussionNotice'.tr()),
          if (widget.lectureId != null && request is RequestSuccess)
            AppButton(
                label: 'dental.askQuestion'.tr(),
                onPressed: () =>
                    context.pushNamed('dentalAskCompose', pathParameters: {
                      'module': widget.courseId,
                      'lecture': widget.lectureId!,
                    })),
          switch (request) {
            null ||
            RequestInitial() ||
            RequestLoading() =>
              const _DiscussionSkeleton(),
            RequestFailure(:final failure) =>
              _RemoteDiscussionError(failure: failure, retry: _load),
            RequestSuccess(:final data) => data.items.isEmpty
                ? MedicalEmpty(
                    icon: Icons.forum_outlined,
                    title: widget.lectureId == null
                        ? 'dental.noMessages'.tr()
                        : 'dental.noQuestions'.tr(),
                    message: 'dental.conversationEmptyHint'.tr())
                : Column(
                    children: [
                      for (final (index, post) in data.items
                          .where((item) => item.parentId == null)
                          .indexed)
                        StaggeredEntrance(
                          index: index,
                          child: PressableScale(
                            child: MedicalPanel(
                              child: AppListTile(
                                title: post.body,
                                subtitle:
                                    _moderationLabel(post.moderationStatus)
                                        .tr(),
                                leading: const Icon(Icons.forum_outlined),
                                onTap: widget.lectureId == null
                                    ? null
                                    : () => context.pushNamed('dentalAskDetail',
                                            pathParameters: {
                                              'module': widget.courseId,
                                              'lecture': widget.lectureId!,
                                              'post': post.id,
                                            }),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          },
          if (widget.lectureId == null && request is RequestSuccess) ...[
            TextField(
                controller: controller,
                maxLines: 3,
                enabled: !sending,
                decoration: InputDecoration(
                    labelText: 'dental.yourMessage'.tr(),
                    border: const OutlineInputBorder())),
            AppButton(
                label: 'dental.submit'.tr(),
                isLoading: sending,
                isSuccess: sent,
                onPressed: sending || sent ? null : _sendConversation),
          ],
        ]);
  }

  Future<void> _sendConversation() async {
    if (controller.text.trim().isEmpty) {
      showGlobalToast(message: 'dental.required'.tr(), status: 'error');
      return;
    }
    setState(() => sending = true);
    await context
        .read<CandidateApiCubit>()
        .postDiscussion(widget.courseId, controller.text.trim());
    if (!mounted) return;
    setState(() => sending = false);
    final request = context.read<CandidateApiCubit>().state.discussions[key];
    if (request is RequestSuccess) {
      controller.clear();
      setState(() => sent = true);
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => sent = false);
      });
    } else if (request case RequestFailure(:final failure)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }
}

class _DiscussionSkeleton extends StatelessWidget {
  const _DiscussionSkeleton();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.surfaceContainerHighest;
    Widget bar(double width) => Container(
          width: width,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        );
    return AppSkeleton(
      child: Column(
        children: [
          for (var index = 0; index < 2; index++)
            MedicalPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(double.infinity),
                  SizedBox(height: AppSpacing.sm),
                  bar(150),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RemoteDiscussionDetail extends StatelessWidget {
  const _RemoteDiscussionDetail(
      {required this.courseId, required this.lectureId, required this.postId});
  final String courseId;
  final String lectureId;
  final String postId;

  @override
  Widget build(BuildContext context) {
    final request = context
        .watch<CandidateApiCubit>()
        .state
        .discussions[CandidateApiCubit.discussionKey(courseId, lectureId)];
    final items = switch (request) {
      RequestSuccess(:final data) => data.items,
      _ => const <ApiDiscussionPostDto>[],
    };
    final post = items.where((item) => item.id == postId).firstOrNull;
    return MedicalScreen(title: 'dental.questionDetails'.tr(), children: [
      switch (request) {
        null ||
        RequestInitial() ||
        RequestLoading() =>
          const _DiscussionSkeleton(),
        RequestFailure(:final failure) => _RemoteDiscussionError(
            failure: failure,
            retry: () {
              context
                  .read<CandidateApiCubit>()
                  .loadDiscussion(courseId, lectureId: lectureId);
            }),
        RequestSuccess() when post == null => MedicalEmpty(
            icon: Icons.error_outline,
            title: 'dental.questionUnavailable'.tr(),
            message: 'dental.tryAgain'.tr()),
        RequestSuccess() => Column(children: [
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  MedicalHeading(post!.body),
                  Text(_moderationLabel(post.moderationStatus).tr()),
                ])),
            for (final reply in items.where((item) => item.parentId == postId))
              MedicalPanel(child: Text(reply.body)),
            AppButton(
                label: 'dental.addReply'.tr(),
                onPressed: () => context.pushNamed('dentalAskCompose',
                    pathParameters: {'module': courseId, 'lecture': lectureId},
                    queryParameters: {'reply': postId})),
          ]),
      },
    ]);
  }
}

class _RemoteDiscussionCompose extends StatefulWidget {
  const _RemoteDiscussionCompose(
      {required this.courseId, required this.lectureId, this.parentId});
  final String courseId;
  final String? lectureId;
  final String? parentId;

  @override
  State<_RemoteDiscussionCompose> createState() =>
      _RemoteDiscussionComposeState();
}

class _RemoteDiscussionComposeState extends State<_RemoteDiscussionCompose> {
  final controller = TextEditingController();
  bool sending = false;
  bool sent = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MedicalScreen(
        title: widget.lectureId == null
            ? 'dental.courseConversation'.tr()
            : widget.parentId == null
                ? 'dental.askQuestion'.tr()
                : 'dental.addReply'.tr(),
        children: [
          Text('dental.serverDiscussionNotice'.tr()),
          TextField(
              controller: controller,
              maxLines: 5,
              enabled: !sending,
              decoration: InputDecoration(
                  labelText: 'dental.yourMessage'.tr(),
                  border: const OutlineInputBorder())),
          AppButton(
              label: 'dental.submit'.tr(),
              isLoading: sending,
              onPressed: sending ? null : _submit),
        ],
      );

  Future<void> _submit() async {
    if (controller.text.trim().isEmpty) {
      showGlobalToast(message: 'dental.required'.tr(), status: 'error');
      return;
    }
    setState(() => sending = true);
    await context.read<CandidateApiCubit>().postDiscussion(
          widget.courseId,
          controller.text.trim(),
          lectureId: widget.lectureId,
          parentId: widget.parentId,
        );
    if (!mounted) return;
    setState(() => sending = false);
    final key =
        CandidateApiCubit.discussionKey(widget.courseId, widget.lectureId);
    final request = context.read<CandidateApiCubit>().state.discussions[key];
    if (request is RequestSuccess) {
      context.pop();
    } else if (request case RequestFailure(:final failure)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }
}

class _RemoteDiscussionError extends StatelessWidget {
  const _RemoteDiscussionError({required this.failure, required this.retry});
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

String _moderationLabel(String status) => switch (status) {
      'pending' => 'dental.moderationPending',
      'approved' => 'dental.sampleDiscussion',
      'rejected' => 'dental.moderationRejected',
      _ => 'status.server',
    };
