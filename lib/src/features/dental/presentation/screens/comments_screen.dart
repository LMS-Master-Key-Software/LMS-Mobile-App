import 'dart:async';

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/comments_cubit.dart';
import 'academy_shared.dart';

/// Comments on a lecture, module or course. [scope] is the contract segment
/// (`lectures`, `modules`, `courses`).
class CommentsScreen extends StatefulWidget {
  const CommentsScreen({
    super.key,
    required this.scope,
    required this.id,
    this.title,
  });

  final String scope;
  final String id;
  final String? title;

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final _composer = TextEditingController();
  String? _replyTo;
  String? _replyToName;

  void _load() => context.read<CommentsCubit>().load(widget.scope, widget.id);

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
    final cubit = context.read<CommentsCubit>();
    final parent = _replyTo;
    final ok = parent == null
        ? await cubit.add(widget.scope, widget.id, text)
        : await cubit.reply(widget.scope, widget.id, parent, text);
    if (!mounted) return;
    if (ok) {
      _composer.clear();
      setState(() {
        _replyTo = null;
        _replyToName = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CommentsCubit>();
    final state = cubit.state;
    return MedicalScreen(
      title: widget.title ?? 'dental.comments'.tr(),
      onRefresh: () async => _load(),
      bottom: _Composer(
        controller: _composer,
        hint: _replyTo == null
            ? 'dental.writeComment'.tr()
            : '${'dental.writeReply'.tr()} · ${_replyToName ?? ''}',
        busy: state.posting,
        failure: state.postFailure,
        onCancelReply: _replyTo == null
            ? null
            : () => setState(() {
                  _replyTo = null;
                  _replyToName = null;
                }),
        onSend: () => unawaited(_send()),
      ),
      children: [
        const MockModeBanner(),
        academyState<List<CommentDto>>(
          state.comments,
          onRetry: _load,
          success: (comments) => comments.isEmpty
              ? MedicalEmpty(
                  icon: Icons.forum_outlined,
                  title: 'dental.comments'.tr(),
                  message: 'dental.noComments'.tr(),
                )
              : Column(
                  children: [
                    for (final comment in comments)
                      CommentTile(
                        comment: comment,
                        onReply: () => setState(() {
                          _replyTo = comment.id;
                          _replyToName = comment.authorName;
                        }),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// One comment plus its replies.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    this.onReply,
    this.depth = 0,
  });

  final CommentDto comment;
  final VoidCallback? onReply;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final pending = comment.moderationStatus == ModerationStatus.pending;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: depth * AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      child: MedicalPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(comment.authorName,
                      style: context.textTheme.titleSmall),
                ),
                if (comment.isInstructor)
                  AcademyBadge(label: 'dental.instructorBadge'.tr()),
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
            Text(comment.body, style: context.textTheme.bodyMedium),
            if (onReply != null && depth == 0) ...[
              SizedBox(height: AppSpacing.xs),
              AppTextButton(
                  label: 'dental.replyAction'.tr(), onPressed: onReply!),
            ],
            for (final reply in comment.replies)
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: CommentTile(comment: reply, depth: depth + 1),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shared composer used by comments and discussion replies.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.hint,
    required this.busy,
    required this.onSend,
    this.failure,
    this.onCancelReply,
  });

  final TextEditingController controller;
  final String hint;
  final bool busy;
  final VoidCallback onSend;
  final Failure? failure;
  final VoidCallback? onCancelReply;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (failure != null)
              Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(failure!.message,
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: context.colors.error)),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (onCancelReply != null)
                  IconButton(
                    onPressed: onCancelReply,
                    icon: const Icon(Icons.close),
                    tooltip: 'dental.cancel'.tr(),
                  ),
                Expanded(
                  child: AppTextField(controller: controller, label: hint),
                ),
                SizedBox(width: AppSpacing.sm),
                AppIconButton(
                  icon: Icons.send,
                  onPressed: busy ? null : onSend,
                  tooltip: 'dental.sendComment'.tr(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
