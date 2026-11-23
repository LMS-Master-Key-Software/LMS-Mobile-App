import 'dart:async';
import 'dart:math' as math;

import 'package:cources/src/imports/imports.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/level_progress_cubit.dart';

/// Shown once the server reports `status: "completed"` for a level.
///
/// Deliberately absent, per the Level Completion handoff:
///
/// * no certificate view and no download button — the app does not own
///   certificates for level completion;
/// * no "resend email" button — the congratulations email is sent by the
///   server and the app has no say in it;
/// * no restart action — a completed level is not restartable, and a newer
///   published release never moves the candidate's pin.
///
/// The only server fact presented is `completed_at`.
class LevelCompletionScreen extends StatefulWidget {
  const LevelCompletionScreen({
    super.key,
    required this.levelId,
    this.levelTitle,
  });

  final String levelId;
  final String? levelTitle;

  @override
  State<LevelCompletionScreen> createState() => _LevelCompletionScreenState();
}

class _LevelCompletionScreenState extends State<LevelCompletionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<LevelProgressCubit>();
      // Only re-read when this screen was opened directly (deep link or a
      // rebuild); the caller usually hands us a fresh pin already.
      if (cubit.progress == null || cubit.levelId != widget.levelId) {
        unawaited(cubit.refresh(widget.levelId));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LevelProgressCubit>().state;
    final progress = switch (state) {
      RequestSuccess(:final data) => data,
      _ => null,
    };

    return MedicalScreen(
      title: 'level.completedTitle'.tr(),
      children: [
        _Celebration(controller: _controller),
        SizedBox(height: AppSpacing.lg),
        Text(
          'level.completedHeadline'.tr(),
          textAlign: TextAlign.center,
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: context.appColors.success,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          widget.levelTitle?.trim().isNotEmpty ?? false
              ? widget.levelTitle!.trim()
              : 'level.completedSubtitle'.tr(),
          textAlign: TextAlign.center,
          style: context.textTheme.titleMedium,
        ),
        SizedBox(height: AppSpacing.lg),
        if (progress != null && progress.completedAt != null)
          _CompletedAtPanel(completedAt: progress.completedAt!)
        else if (state is RequestLoading<LevelProgressDto?>)
          const MedicalListSkeleton(items: 1),
        SizedBox(height: AppSpacing.md),
        // The server sends the congratulations email. The app only says so.
        MedicalPanel(
          child: Row(
            children: [
              Icon(Icons.mark_email_read_outlined,
                  color: context.colors.primary),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: Text('level.completedEmailNotice'.tr())),
            ],
          ),
        ),
        AppButton(
          key: const Key('level-completed-continue'),
          label: 'level.backToLearning'.tr(),
          isFullWidth: true,
          onPressed: () => context.go(AppRoutes.academyLearning),
        ),
      ],
    );
  }
}

class _CompletedAtPanel extends StatelessWidget {
  const _CompletedAtPanel({required this.completedAt});

  final DateTime completedAt;

  @override
  Widget build(BuildContext context) {
    final local = completedAt.toLocal();
    final formatted =
        DateFormat.yMMMMd(context.locale.toString()).add_jm().format(local);
    return MedicalPanel(
      child: Column(
        children: [
          Text(
            'level.completedOn'.tr(),
            style: context.textTheme.bodySmall
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            formatted,
            key: const Key('level-completed-at'),
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// A restrained, theme-aware burst behind the completion badge.
class _Celebration extends StatelessWidget {
  const _Celebration({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final success = context.appColors.success;
    return SizedBox(
      height: 180,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _BurstPainter(
              progress: Curves.easeOutCubic.transform(controller.value),
              color: success,
            ),
            child: child,
          );
        },
        child: Center(
          child: Icon(
            Icons.emoji_events_outlined,
            size: 88,
            color: success,
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    const rays = 12;
    final maxRadius = math.min(size.width, size.height) / 2;
    for (var i = 0; i < rays; i++) {
      final angle = (math.pi * 2 / rays) * i;
      final start = 54 + (maxRadius - 54) * 0.35 * progress;
      final end = start + 18 * progress;
      paint.color = color.withValues(alpha: 0.35 * (1 - progress) + 0.15);
      canvas.drawLine(
        center + Offset(math.cos(angle) * start, math.sin(angle) * start),
        center + Offset(math.cos(angle) * end, math.sin(angle) * end),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
