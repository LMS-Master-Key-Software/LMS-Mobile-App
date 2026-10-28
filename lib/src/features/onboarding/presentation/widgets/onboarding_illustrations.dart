import 'dart:math' as math;

import 'package:cources/src/shared/widgets/brand/brand_mark.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum OnboardingVisual { mentor, protectedLearning, practice }

/// Original vector-style onboarding compositions. No external artwork or
/// institutional marks are used.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.visual,
  });

  final OnboardingVisual visual;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: AspectRatio(
          aspectRatio: 1,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 360,
              height: 360,
              child: switch (visual) {
                OnboardingVisual.mentor => const _MentorVisual(),
                OnboardingVisual.protectedLearning =>
                  const _ProtectedLearningVisual(),
                OnboardingVisual.practice => const _PracticeVisual(),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MentorVisual extends StatelessWidget {
  const _MentorVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: _StageBackdrop(accentTop: 22)),
        Positioned(
          left: 55,
          top: 34,
          child: Container(
            width: 258,
            height: 258,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.18, -0.3),
                colors: [Color(0xFFF8FCFF), Color(0xFFDCEEFF)],
              ),
              border: Border.all(color: Colors.white, width: 8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3787FF).withValues(alpha: 0.08),
                  blurRadius: 46,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
          ),
        ),
        const _FloatingCard(
          left: 14,
          top: 72,
          rotate: -0.09,
          width: 128,
          icon: Icons.school_outlined,
          labelKey: 'onboarding.expert_led',
          accent: Color(0xFF3787FF),
        ),
        const _FloatingCard(
          right: 6,
          top: 132,
          rotate: 0.07,
          width: 120,
          icon: Icons.play_arrow_rounded,
          labelKey: 'onboarding.lectures',
          accent: Color(0xFFFF9D42),
          filledIcon: true,
        ),
        Positioned(
          right: 30,
          top: 48,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: _softShadow,
              border: Border.all(color: const Color(0xFFE4EFF9)),
            ),
            child: const Center(
              child: ToothGlyph(size: 30, color: Color(0xFF3787FF)),
            ),
          ),
        ),
        Positioned(
          left: 27,
          bottom: 49,
          child: _GlassPill(
            icon: Icons.biotech_outlined,
            label: 'onboarding.clinical'.tr(),
            background: const Color(0xFFFFF3E6),
            foreground: const Color(0xFFC46B18),
          ),
        ),
        Positioned(
          right: 22,
          bottom: 70,
          child: _GlassPill(
            icon: Icons.auto_awesome_rounded,
            label: 'onboarding.focused'.tr(),
            background: Colors.white,
            foreground: const Color(0xFF3787FF),
          ),
        ),
        Positioned(
          left: 142,
          bottom: 32,
          child: Container(
            width: 100,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF3787FF).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        const Positioned(
          left: 167,
          bottom: 61,
          child: _DoctorFigure(),
        ),
        Positioned(
          left: 58,
          top: 202,
          child: _Sparkle(
            size: 18,
            color: const Color(0xFFFF9D42).withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _DoctorFigure extends StatelessWidget {
  const _DoctorFigure();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 214,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 148,
              height: 132,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xFFF2F8FE)],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(66),
                  bottom: Radius.circular(24),
                ),
                border: Border.all(color: const Color(0xFFDCEAF7), width: 1.5),
                boxShadow: _softShadow,
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            child: Container(
              width: 55,
              height: 82,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF62AAFF), Color(0xFF3787FF)],
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                  bottom: Radius.circular(10),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 72,
            left: 44,
            child: Container(
              width: 62,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const Positioned(
            top: 12,
            child: SizedBox(
              width: 84,
              height: 93,
              child: CustomPaint(painter: _DoctorFacePainter()),
            ),
          ),
          Positioned(
            top: 4,
            child: Container(
              width: 76,
              height: 45,
              decoration: const BoxDecoration(
                color: Color(0xFF142D4E),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(42),
                  bottom: Radius.circular(22),
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 11,
            child: Container(
              width: 13,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFF142D4E),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 11,
            child: Container(
              width: 13,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFF142D4E),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          Positioned(
            top: 6,
            left: 8,
            child: Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 47,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFF23456F),
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 38,
            right: 33,
            child: Container(
              width: 26,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFD5A8)),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            right: 41,
            child: Container(
              width: 10,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFFF9D42),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const Positioned(
            bottom: 19,
            child: SizedBox(
              width: 122,
              height: 70,
              child: CustomPaint(painter: _StethoscopePainter()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtectedLearningVisual extends StatelessWidget {
  const _ProtectedLearningVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: _StageBackdrop(accentTop: 28)),
        Positioned(
          left: 48,
          top: 24,
          child: Container(
            width: 264,
            height: 286,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF7FBFF), Color(0xFFDCEEFF)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 106,
          top: 30,
          child: Transform.rotate(
            angle: 0.045,
            child: const _PhoneMockup(),
          ),
        ),
        const Positioned(
          right: 10,
          top: 56,
          child: _MetricCard(
            icon: Icons.shield_outlined,
            titleKey: 'onboarding.protected',
            value: '100%',
            accent: Color(0xFF2E8B72),
            background: Color(0xFFECFAF5),
          ),
        ),
        const Positioned(
          left: 12,
          top: 168,
          child: _ProgressRingCard(),
        ),
        Positioned(
          left: 38,
          top: 82,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: _softShadow,
              border: Border.all(color: const Color(0xFFE4EFF9)),
            ),
            child: const Center(
              child: ToothGlyph(size: 26, color: Color(0xFF3787FF)),
            ),
          ),
        ),
        Positioned(
          left: 32,
          bottom: 46,
          child: _GlassPill(
            icon: Icons.play_circle_outline_rounded,
            label: 'onboarding.resume_anytime'.tr(),
            background: Colors.white,
            foreground: const Color(0xFF3787FF),
          ),
        ),
        Positioned(
          right: 22,
          bottom: 46,
          child: _Sparkle(
            size: 20,
            color: const Color(0xFFFF9D42).withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _PhoneMockup extends StatelessWidget {
  const _PhoneMockup();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 156,
      height: 300,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFF10233F),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10233F).withValues(alpha: 0.23),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF9FCFF), Colors.white],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 7,
                left: 49,
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10233F),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 20, 9, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFF62AAFF), Color(0xFF3787FF)],
                            ),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 11,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'onboarding.dental_lecture'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF10233F),
                              fontSize: 7,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.more_horiz,
                          color: Color(0xFF7C91AA),
                          size: 12,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 108,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0C3D6E), Color(0xFF3787FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF3787FF).withValues(alpha: 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -12,
                            top: -14,
                            child: Container(
                              width: 78,
                              height: 78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                          ),
                          const Center(
                            child: _PlayCircle(size: 42),
                          ),
                          Positioned(
                            left: 10,
                            bottom: 8,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.shield_rounded,
                                  size: 9,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'onboarding.protected'.tr(),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 6,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '02:14',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'onboarding.oralsurgery_title'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF10233F),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'onboarding.oralsurgery_subtitle'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF7C91AA),
                        fontSize: 6.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: const LinearProgressIndicator(
                        value: 0.64,
                        minHeight: 5,
                        backgroundColor: Color(0xFFE4F1F8),
                        valueColor: AlwaysStoppedAnimation(
                          Color(0xFF3787FF),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'onboarding.lecture_progress'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF7C91AA),
                              fontSize: 6,
                            ),
                          ),
                        ),
                        const Text(
                          '64%',
                          style: TextStyle(
                            color: Color(0xFF3787FF),
                            fontSize: 6.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    const _LessonLine(active: true),
                    const SizedBox(height: 6),
                    const _LessonLine(active: false),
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

class _LessonLine extends StatelessWidget {
  const _LessonLine({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: active ? const Color(0xFFE4F1F8) : const Color(0xFFF4F8FB),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            active ? Icons.play_arrow_rounded : Icons.lock_outline_rounded,
            size: 10,
            color: active ? const Color(0xFF3787FF) : const Color(0xFF9FB2C6),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFB8D9F5)
                      : const Color(0xFFE7EEF5),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 3),
              FractionallySizedBox(
                widthFactor: 0.62,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF3F8),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PracticeVisual extends StatelessWidget {
  const _PracticeVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: _StageBackdrop(accentTop: 16)),
        Positioned(
          left: 48,
          top: 24,
          child: Container(
            width: 266,
            height: 266,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF8FCFF), Color(0xFFDAEDFF)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 70,
          top: 58,
          child: Transform.rotate(
            angle: -0.025,
            child: const _QuizCard(),
          ),
        ),
        const Positioned(
          right: 18,
          top: 48,
          child: _ScoreRing(),
        ),
        const Positioned(
          left: 17,
          bottom: 86,
          child: _MedalBadge(),
        ),
        Positioned(
          right: 30,
          bottom: 58,
          child: _GlassPill(
            icon: Icons.local_fire_department_outlined,
            label: 'onboarding.streak'.tr(),
            background: const Color(0xFFFFF3E6),
            foreground: const Color(0xFFC46B18),
          ),
        ),
        Positioned(
          left: 33,
          top: 76,
          child: _Sparkle(
            size: 17,
            color: const Color(0xFF3787FF).withValues(alpha: 0.55),
          ),
        ),
        Positioned(
          right: 26,
          bottom: 140,
          child: _Sparkle(
            size: 13,
            color: const Color(0xFFFF9D42).withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 226,
      height: 254,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2EEF9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1C4C7A).withValues(alpha: 0.13),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F1F8),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.psychology_outlined,
                  size: 16,
                  color: Color(0xFF3787FF),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'onboarding.question'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF10233F),
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '08/10',
                style: TextStyle(
                  color: const Color(0xFF3787FF).withValues(alpha: 0.85),
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            height: 5,
            width: 148,
            decoration: BoxDecoration(
              color: const Color(0xFFDDEAF5),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 5,
            width: 94,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF3F8),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 14),
          const _AnswerTile(label: 'A', selected: true),
          const SizedBox(height: 7),
          const _AnswerTile(label: 'B'),
          const SizedBox(height: 7),
          const _AnswerTile(label: 'C'),
          const Spacer(),
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF2E8B72),
                size: 13,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'onboarding.correct'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF2E8B72),
                    fontSize: 6.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF3787FF),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'onboarding.next'.tr(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFEDF6FF) : const Color(0xFFF8FBFD),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? const Color(0xFF8FC5FF) : const Color(0xFFEDF3F8),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 17,
            height: 17,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF3787FF) : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected
                    ? const Color(0xFF3787FF)
                    : const Color(0xFFDCE8F2),
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF7C91AA),
                fontSize: 6,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFB5D9FF)
                    : const Color(0xFFE4ECF3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          if (selected) ...[
            const SizedBox(width: 7),
            const Icon(
              Icons.check_rounded,
              color: Color(0xFF3787FF),
              size: 13,
            ),
          ],
        ],
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: _softShadow,
        border: Border.all(color: const Color(0xFFE5F0FA)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: _ProgressRingPainter(
                progress: 0.76,
                color: Color(0xFF3787FF),
                track: Color(0xFFE4F1F8),
                strokeWidth: 7,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '76%',
                style: TextStyle(
                  color: Color(0xFF10233F),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'onboarding.score'.tr(),
                style: const TextStyle(
                  color: Color(0xFF7C91AA),
                  fontSize: 5.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedalBadge extends StatelessWidget {
  const _MedalBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFE4C6), width: 4),
        boxShadow: _softShadow,
      ),
      child: Center(
        child: Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFC46B), Color(0xFFFF9D42)],
            ),
          ),
          child: const Icon(
            Icons.workspace_premium_rounded,
            color: Colors.white,
            size: 29,
          ),
        ),
      ),
    );
  }
}

class _ProgressRingCard extends StatelessWidget {
  const _ProgressRingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: _softShadow,
        border: Border.all(color: const Color(0xFFE5F0FA)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: _ProgressRingPainter(
                progress: 0.64,
                color: Color(0xFF2E8B72),
                track: Color(0xFFE4F4EF),
                strokeWidth: 6,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '64%',
                style: TextStyle(
                  color: Color(0xFF10233F),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              Text(
                'onboarding.done'.tr(),
                style: const TextStyle(
                  color: Color(0xFF7C91AA),
                  fontSize: 5.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.titleKey,
    required this.value,
    required this.accent,
    required this.background,
  });

  final IconData icon;
  final String titleKey;
  final String value;
  final Color accent;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.06,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5F0FA)),
          boxShadow: _softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 15, color: accent),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              titleKey.tr(),
              style: const TextStyle(
                color: Color(0xFF7C91AA),
                fontSize: 6.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingCard extends StatelessWidget {
  const _FloatingCard({
    this.left,
    required this.top,
    required this.rotate,
    required this.width,
    required this.icon,
    required this.labelKey,
    required this.accent,
    this.right,
    this.filledIcon = false,
  });

  final double? left;
  final double? right;
  final double top;
  final double rotate;
  final double width;
  final IconData icon;
  final String labelKey;
  final Color accent;
  final bool filledIcon;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: Transform.rotate(
        angle: rotate,
        child: Container(
          width: width,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE5F0FA)),
            boxShadow: _softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: filledIcon ? accent : accent.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: filledIcon ? Colors.white : accent,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  labelKey.tr(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF415A76),
                    fontSize: 7.5,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: foreground.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: foreground.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 7,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayCircle extends StatelessWidget {
  const _PlayCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10233F).withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.play_arrow_rounded,
        color: Color(0xFF3787FF),
        size: 24,
      ),
    );
  }
}

class _StageBackdrop extends StatelessWidget {
  const _StageBackdrop({required this.accentTop});

  final double accentTop;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: accentTop,
          left: 20,
          right: 20,
          child: const CustomPaint(
            size: Size(320, 280),
            painter: _OrbitPainter(),
          ),
        ),
        Positioned(
          top: 2,
          left: 94,
          child: Container(
            width: 172,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFF3787FF).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        Positioned(
          bottom: 16,
          left: 82,
          child: Container(
            width: 196,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF9CC7E8).withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFF8CC4E9).withValues(alpha: 0.20);
    canvas.drawCircle(center, size.width * 0.39, line);
    canvas.drawCircle(center, size.width * 0.495, line);

    final dot = Paint()..color = const Color(0xFF3787FF).withValues(alpha: 0.3);
    for (final angle in [0.28, 1.72, 3.3, 4.6, 5.65]) {
      final offset = Offset(
        center.dx + math.cos(angle) * size.width * 0.495,
        center.dy + math.sin(angle) * size.width * 0.495,
      );
      canvas.drawCircle(offset, 3.2, dot);
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => false;
}

class _DoctorFacePainter extends CustomPainter {
  const _DoctorFacePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final skin = Paint()..color = const Color(0xFFF3C9AB);
    final faceRect = Rect.fromLTWH(7, 16, size.width - 14, size.height - 18);
    canvas.drawOval(faceRect, skin);

    final ear = Paint()..color = const Color(0xFFE6B795);
    canvas.drawCircle(Offset(7, size.height * 0.55), 7, ear);
    canvas.drawCircle(Offset(size.width - 7, size.height * 0.55), 7, ear);

    final eye = Paint()..color = const Color(0xFF243C58);
    canvas.drawCircle(Offset(size.width * 0.35, size.height * 0.52), 2.4, eye);
    canvas.drawCircle(Offset(size.width * 0.65, size.height * 0.52), 2.4, eye);

    final smile = Paint()
      ..color = const Color(0xFFB36D54)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final smilePath = Path()
      ..moveTo(size.width * 0.4, size.height * 0.70)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.78,
        size.width * 0.61,
        size.height * 0.70,
      );
    canvas.drawPath(smilePath, smile);

    final cheek = Paint()
      ..color = const Color(0xFFFF9D7A).withValues(alpha: 0.18);
    canvas.drawCircle(
      Offset(size.width * 0.25, size.height * 0.65),
      5,
      cheek,
    );
    canvas.drawCircle(
      Offset(size.width * 0.75, size.height * 0.65),
      5,
      cheek,
    );
  }

  @override
  bool shouldRepaint(_DoctorFacePainter oldDelegate) => false;
}

class _StethoscopePainter extends CustomPainter {
  const _StethoscopePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final tube = Paint()
      ..color = const Color(0xFF50779F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.25, 2)
      ..cubicTo(
        size.width * 0.23,
        size.height * 0.3,
        size.width * 0.42,
        size.height * 0.47,
        size.width * 0.48,
        size.height * 0.72,
      )
      ..cubicTo(
        size.width * 0.52,
        size.height * 0.9,
        size.width * 0.37,
        size.height * 0.95,
        size.width * 0.3,
        size.height * 0.8,
      )
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.66,
        size.width * 0.34,
        size.height * 0.56,
        size.width * 0.47,
        size.height * 0.61,
      );
    canvas.drawPath(path, tube);
    canvas.drawCircle(
      Offset(size.width * 0.71, 2),
      4.5,
      Paint()..color = const Color(0xFF50779F),
    );
    canvas.drawCircle(
      Offset(size.width * 0.47, size.height * 0.64),
      7,
      Paint()..color = const Color(0xFFDCEAF7),
    );
    canvas.drawCircle(
      Offset(size.width * 0.47, size.height * 0.64),
      3.5,
      Paint()..color = const Color(0xFF3787FF),
    );
  }

  @override
  bool shouldRepaint(_StethoscopePainter oldDelegate) => false;
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = rect.center;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.track != track ||
      oldDelegate.strokeWidth != strokeWidth;
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SparklePainter(color)),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final path = Path()
      ..moveTo(center.dx, 0)
      ..quadraticBezierTo(center.dx, center.dy, size.width, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, size.height)
      ..quadraticBezierTo(center.dx, center.dy, 0, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color;
}

const _softShadow = [
  BoxShadow(
    color: Color(0x141C4C7A),
    blurRadius: 22,
    offset: Offset(0, 10),
  ),
  BoxShadow(
    color: Color(0x0A1C4C7A),
    blurRadius: 6,
    offset: Offset(0, 3),
  ),
];
