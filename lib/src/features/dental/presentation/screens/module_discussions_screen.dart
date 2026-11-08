import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/discussions_cubit.dart';
import 'academy_shared.dart';
import 'comments_screen.dart';

/// `GET /v1/modules/{module}/discussions` — separate from lecture comments.
class ModuleDiscussionsScreen extends StatefulWidget {
  const ModuleDiscussionsScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  State<ModuleDiscussionsScreen> createState() =>
      _ModuleDiscussionsScreenState();
}

class _ModuleDiscussionsScreenState extends State<ModuleDiscussionsScreen> {
  void _load() => context.read<DiscussionsCubit>().load(widget.moduleId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _compose() async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final cubit = context.read<DiscussionsCubit>();
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MedicalHeading('dental.startDiscussion'.tr()),
            SizedBox(height: AppSpacing.md),
            AppTextField(
                controller: titleController,
                label: 'dental.discussionTitle'.tr()),
            SizedBox(height: AppSpacing.md),
            AppTextArea(
                controller: bodyController,
                label: 'dental.discussionBody'.tr()),
            SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'dental.sendComment'.tr(),
              onPressed: () async {
                final ok = await cubit.start(
                  widget.moduleId,
                  titleController.text,
                  bodyController.text,
                );
                if (sheetContext.mounted && ok) {
                  Navigator.of(sheetContext).pop(true);
                }
              },
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    bodyController.dispose();
    if ((created ?? false) && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<DiscussionsCubit>();
    final state = cubit.state;
    return Scaffold(
      appBar: AppTopBar(title: 'dental.discussions'.tr()),
      floatingActionButton: AppFab(
        icon: Icons.add_comment_outlined,
        label: 'dental.startDiscussion'.tr(),
        extended: true,
        onPressed: () => unawaited(_compose()),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _load(),
          child: ListView(
            padding: EdgeInsets.all(AppSpacing.lg),
            children: [
              const MockModeBanner(),
              if (state.postFailure != null)
                Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(state.postFailure!.message,
                      style: context.textTheme.bodySmall
                          ?.copyWith(color: context.colors.error)),
                ),
              academyState<List<DiscussionThreadDto>>(
                state.threads,
                onRetry: _load,
                success: (threads) => threads.isEmpty
                    ? MedicalEmpty(
                        icon: Icons.groups_outlined,
                        title: 'dental.discussions'.tr(),
                        message: 'dental.noDiscussions'.tr(),
                      )
                    : Column(
                        children: [
                          for (final thread in threads)
                            _ThreadTile(
                              thread: thread,
                              onTap: () => context.pushNamed(
                                'moduleDiscussionDetail',
                                pathParameters: {
                                  'module': widget.moduleId,
                                  'thread': thread.id,
                                },
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({required this.thread, required this.onTap});

  final DiscussionThreadDto thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pending = thread.moderationStatus == ModerationStatus.pending;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child:
                      Text(thread.title, style: context.textTheme.titleSmall),
                ),
                if (thread.resolved)
                  AcademyBadge(label: 'dental.discussionResolved'.tr()),
                if (pending) ...[
                  SizedBox(width: AppSpacing.xs),
                  AcademyBadge(
                    label: 'dental.awaitingModeration'.tr(),
                    tone: context.colors.tertiary,
                  ),
                ],
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Text(thread.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall),
            SizedBox(height: AppSpacing.xs),
            Text(
              '${thread.authorName} · ${thread.repliesCount} '
              '${'dental.repliesCount'.tr()}',
              style: context.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// One thread with its replies.
class DiscussionDetailScreen extends StatefulWidget {
  const DiscussionDetailScreen({
    super.key,
    required this.moduleId,
    required this.threadId,
  });

  final String moduleId;
  final String threadId;

  @override
  State<DiscussionDetailScreen> createState() => _DiscussionDetailScreenState();
}

class _DiscussionDetailScreenState extends State<DiscussionDetailScreen> {
  final _composer = TextEditingController();

  void _load() => context
      .read<DiscussionsCubit>()
      .openThread(widget.moduleId, widget.threadId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty) return;
    final ok = await context
        .read<DiscussionsCubit>()
        .reply(widget.moduleId, widget.threadId, text);
    if (mounted && ok) _composer.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<DiscussionsCubit>();
    final state = cubit.state;
    return MedicalScreen(
      title: 'dental.discussions'.tr(),
      onRefresh: () async => _load(),
      bottom: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: AppTextField(
                    controller: _composer, label: 'dental.writeReply'.tr()),
              ),
              SizedBox(width: AppSpacing.sm),
              AppIconButton(
                icon: Icons.send,
                onPressed: state.posting ? null : () => unawaited(_send()),
                tooltip: 'dental.sendComment'.tr(),
              ),
            ],
          ),
        ),
      ),
      children: [
        const MockModeBanner(),
        academyState<DiscussionThreadDto>(
          state.detail,
          onRetry: _load,
          success: (thread) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MedicalPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MedicalHeading(thread.title),
                    SizedBox(height: AppSpacing.xs),
                    Text(thread.body),
                    SizedBox(height: AppSpacing.xs),
                    Text(thread.authorName,
                        style: context.textTheme.labelSmall),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.md),
              if (thread.replies.isEmpty)
                Text('dental.noComments'.tr(),
                    style: context.textTheme.bodySmall)
              else
                for (final reply in thread.replies) CommentTile(comment: reply),
            ],
          ),
        ),
      ],
    );
  }
}
