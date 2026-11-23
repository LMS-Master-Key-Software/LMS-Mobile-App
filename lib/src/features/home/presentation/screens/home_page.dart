import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/courses/presentation/widgets/medical_course_card.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/home/presentation/screens/dental_home_tabs.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_api_cubit.dart';
import 'package:cources/src/services/api/api_runtime.dart';
import '../../../dental/presentation/screens/level_screens.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final tab = context.select((CourseBloc bloc) => bloc.state.tabIndex);
    if (GoRouterState.of(context).uri.queryParameters['tab'] == 'learning' &&
        tab != 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.read<CourseBloc>().add(const CourseTabChanged(1));
        }
      });
    }
    const pages = <Widget>[
      DentalHomeTab(),
      DentalLearningTab(),
      DentalDiscussionsTab(),
      DentalProfileTab(),
    ];
    final selectedIndex = tab.clamp(0, pages.length - 1);
    final notifications =
        context.watch<CandidateApiCubit>().state.notifications;
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real &&
        notifications is RequestInitial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.read<CandidateApiCubit>().loadNotifications();
        }
      });
    }
    final unread = switch (notifications) {
      RequestSuccess(:final data) =>
        data.items.where((item) => !item.read).length,
      _ => 0,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text([
          'medical.home',
          'mvp.my_learning',
          'dental.discussions',
          'dental.navProfile',
        ][selectedIndex]
            .tr()),
        actions: [
          AnimatedNotificationBell(
            unread: unread,
            tooltip: 'medical.notifications'.tr(),
            onPressed: () => context.pushNamed('notifications'),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          switchInCurve: AppCurves.decelerate,
          switchOutCurve: AppCurves.standard,
          transitionBuilder: (child, animation) {
            final fade = CurvedAnimation(
              parent: animation,
              curve: AppCurves.decelerate,
            );
            return FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.015),
                  end: Offset.zero,
                ).animate(fade),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey('$selectedIndex-${locale.languageCode}'),
            child: pages[selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: PremiumFloatingBottomNav(
        selectedIndex: selectedIndex,
        icons: const [
          Icons.home_rounded,
          Icons.school_rounded,
          Icons.forum_rounded,
          Icons.person_rounded,
        ],
        inactiveIcons: const [
          Icons.home_outlined,
          Icons.school_outlined,
          Icons.forum_outlined,
          Icons.person_outline_rounded,
        ],
        labels: [
          'medical.home'.tr(),
          'mvp.my_learning'.tr(),
          'dental.discussions'.tr(),
          'dental.navProfile'.tr(),
        ],
        onDestinationSelected: (index) {
          if (GoRouterState.of(context)
              .uri
              .queryParameters
              .containsKey('tab')) {
            context.go(AppRoutes.home);
          }
          context.read<CourseBloc>().add(CourseTabChanged(index));
        },
      ),
    );
  }
}

/// Keeps the older marketplace demo reachable in debug builds for regression QA.
class LegacyCatalogScreen extends StatelessWidget {
  const LegacyCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select((CourseBloc bloc) => bloc.state.tabIndex);
    const pages = <Widget>[
      LegacyHomeTab(),
      LegacyCoursesTab(),
      LegacySearchTab(),
      LegacySavedTab(),
      LegacyAccountTab(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[tab.clamp(0, pages.length - 1)]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.clamp(0, pages.length - 1),
        onDestinationSelected: (index) =>
            context.read<CourseBloc>().add(CourseTabChanged(index)),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              label: 'medical.home'.tr()),
          NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              label: 'medical.courses'.tr()),
          NavigationDestination(
              icon: const Icon(Icons.search), label: 'medical.search'.tr()),
          NavigationDestination(
              icon: const Icon(Icons.bookmark_border),
              label: 'medical.saved'.tr()),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: 'medical.account'.tr()),
        ],
      ),
    );
  }
}

class LegacyHomeTab extends StatelessWidget {
  const LegacyHomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    final courses = context.watch<CourseBloc>().state.courses;
    final learning = context.watch<LearningBloc>().state;
    final candidate = context.watch<CandidateCubit>().state;
    final enrolled =
        courses.where((course) => learning.hasAccess(course.id)).toList();
    return ListView(padding: EdgeInsets.all(AppSpacing.pagePadding), children: [
      Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('medical.greeting'.tr(),
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant)),
          Text('medical.learn_today'.tr(),
              style: context.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ])),
        IconButton(
            tooltip: 'medical.notifications'.tr(),
            onPressed: () => context.pushNamed('notifications'),
            icon: const Icon(Icons.notifications_none_rounded)),
      ]),
      SizedBox(height: AppSpacing.lg),
      Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: AppBorders.card,
            boxShadow: AppShadows.card),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('dental.platform'.tr(),
              style: context.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.sm),
          Text(candidate.status == VerificationStatus.approved
              ? '${'dental.approved'.tr()} · ${'dental.level'.tr()} ${candidate.level ?? '—'}'
              : 'dental.dashboardPendingHint'.tr()),
          SizedBox(height: AppSpacing.md),
          AppButton(
              label: candidate.status == VerificationStatus.unregistered
                  ? 'dental.beginDemo'.tr()
                  : 'dental.dashboard'.tr(),
              onPressed: () => context.pushNamed(
                  candidate.status == VerificationStatus.unregistered
                      ? 'candidateWelcome'
                      : 'dentalDashboard')),
        ]),
      ),
      SizedBox(height: AppSpacing.lg),
      Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
            color: context.colors.primary,
            borderRadius: AppBorders.xl,
            boxShadow: AppShadows.card),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('medical.hero_title'.tr(),
              style: context.textTheme.headlineSmall?.copyWith(
                  color: context.colors.onPrimary,
                  fontWeight: FontWeight.w700)),
          SizedBox(height: AppSpacing.sm),
          Text('medical.hero_subtitle'.tr(),
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colors.onPrimary)),
          SizedBox(height: AppSpacing.lg),
          AppButton(
              label: 'dental.dashboard'.tr(),
              onPressed: () => context.pushNamed('dentalDashboard'),
              color: context.colors.onPrimary,
              textColor: context.colors.primary),
        ]),
      ),
      SizedBox(height: AppSpacing.lg),
      _SectionHeader(title: 'medical.my_courses'.tr()),
      SizedBox(height: AppSpacing.md),
      if (enrolled.isEmpty)
        AppListTile(
            title: 'mvp.no_enrollments'.tr(),
            subtitle: 'mvp.explore_to_enroll'.tr(),
            leading: const Icon(Icons.school_outlined),
            onTap: () =>
                context.read<CourseBloc>().add(const CourseTabChanged(1)))
      else
        ...enrolled.map((course) => Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: MedicalCourseCard(course: course, compact: true))),
      AppButton(
          label: 'mvp.my_learning'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.pushNamed('myLearning')),
      SizedBox(height: AppSpacing.sm),
      AppButton(
          label: 'wave.studentDashboard'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.pushNamed('studentDashboard')),
      SizedBox(height: AppSpacing.sm),
      AppButton(
          label: 'wave.specialties'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.pushNamed('specialties')),
      SizedBox(height: AppSpacing.lg),
      _SectionHeader(title: 'medical.recommended'.tr()),
      SizedBox(height: AppSpacing.md),
      ...courses.skip(1).map((course) => Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: MedicalCourseCard(course: course))),
    ]);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(title,
                style: context.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700))),
        TextButton(
            onPressed: () =>
                context.read<CourseBloc>().add(const CourseTabChanged(1)),
            child: Text('medical.see_all'.tr())),
      ]);
}

class LegacyCoursesTab extends StatelessWidget {
  const LegacyCoursesTab({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CourseBloc>().state;
    return ListView(padding: EdgeInsets.all(AppSpacing.pagePadding), children: [
      Text('medical.choose_course'.tr(),
          style: context.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
      SizedBox(height: AppSpacing.lg),
      AppButton(
          label: 'mvp.advanced_filters'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.pushNamed('advancedFilters')),
      SizedBox(height: AppSpacing.sm),
      AppButton(
          label: 'wave.studyTools'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.pushNamed('studyTools')),
      SizedBox(height: AppSpacing.md),
      Wrap(
          spacing: AppSpacing.sm,
          children: ['All', 'Anatomy', 'Cardiology', 'Pharmacology']
              .map((category) => ChoiceChip(
                    label:
                        Text(category == 'All' ? 'medical.all'.tr() : category),
                    selected: state.category == category,
                    onSelected: (_) => context
                        .read<CourseBloc>()
                        .add(CourseCategoryChanged(category)),
                  ))
              .toList()),
      SizedBox(height: AppSpacing.lg),
      if (state.filtered.isEmpty)
        Center(child: Text('medical.no_results'.tr())),
      ...state.filtered.map((course) => Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: MedicalCourseCard(course: course))),
    ]);
  }
}

class LegacySearchTab extends StatelessWidget {
  const LegacySearchTab({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CourseBloc>().state;
    return ListView(padding: EdgeInsets.all(AppSpacing.pagePadding), children: [
      Text('medical.search'.tr(),
          style: context.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
      SizedBox(height: AppSpacing.lg),
      AppSearchField(
          hint: 'medical.search_hint'.tr(),
          onChanged: (query) =>
              context.read<CourseBloc>().add(CourseSearchChanged(query))),
      SizedBox(height: AppSpacing.lg),
      AppButton(
          label: 'mvp.advanced_filters'.tr(),
          variant: ButtonVariant.outline,
          isFullWidth: true,
          onPressed: () => context.pushNamed('advancedFilters')),
      SizedBox(height: AppSpacing.md),
      Text(
          state.query.isEmpty
              ? 'medical.top_courses'.tr()
              : 'medical.results'.tr(),
          style: context.textTheme.titleLarge),
      SizedBox(height: AppSpacing.md),
      if (state.filtered.isEmpty)
        Center(
            child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Text('medical.no_results'.tr())))
      else
        ...state.filtered.map((course) => Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: MedicalCourseCard(course: course))),
    ]);
  }
}

class LegacySavedTab extends StatelessWidget {
  const LegacySavedTab({super.key});
  @override
  Widget build(BuildContext context) {
    final saved = context.watch<CourseBloc>().state.saved;
    return ListView(padding: EdgeInsets.all(AppSpacing.pagePadding), children: [
      Text('medical.saved'.tr(),
          style: context.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
      SizedBox(height: AppSpacing.lg),
      if (saved.isEmpty)
        Column(children: [
          SizedBox(height: AppSpacing.xxxl),
          Icon(Icons.bookmark_border_rounded,
              size: AppSpacing.xxxl, color: context.colors.primary),
          SizedBox(height: AppSpacing.lg),
          Text('medical.nothing_saved'.tr(),
              style: context.textTheme.titleLarge),
          SizedBox(height: AppSpacing.sm),
          Text('medical.saved_hint'.tr(),
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant)),
          SizedBox(height: AppSpacing.lg),
          AppButton(
              label: 'medical.explore_courses'.tr(),
              onPressed: () =>
                  context.read<CourseBloc>().add(const CourseTabChanged(1))),
        ])
      else
        ...saved.map((course) => Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: MedicalCourseCard(course: course))),
    ]);
  }
}

class LegacyAccountTab extends StatelessWidget {
  const LegacyAccountTab({super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: EdgeInsets.all(AppSpacing.pagePadding), children: [
        Text('medical.account'.tr(),
            style: context.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: AppSpacing.lg),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.9, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 280),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: CircleAvatar(
              radius: AppSpacing.xl, child: const Icon(Icons.person_outline)),
        ),
        SizedBox(height: AppSpacing.md),
        Center(
            child: Text(
                context.watch<ProfileCubit>().state == 'Guest student'
                    ? 'medical.guest_student'.tr()
                    : context.watch<ProfileCubit>().state,
                style: context.textTheme.titleLarge)),
        SizedBox(height: AppSpacing.xl),
        AppListTile(
            title: 'medical.my_courses'.tr(),
            leading: const Icon(Icons.menu_book_outlined),
            onTap: () => context.pushNamed('myLearning')),
        AppListTile(
            title: 'dental.dashboard'.tr(),
            leading: const Icon(Icons.school_outlined),
            onTap: () => context.pushNamed('dentalDashboard')),
        AppListTile(
            title: 'dental.myLevel'.tr(),
            leading: const Icon(Icons.layers_outlined),
            onTap: () => openLevelLibrary(context)),
        AppListTile(
            title: 'dental.deviceInfo'.tr(),
            leading: const Icon(Icons.phonelink_lock_outlined),
            onTap: () => context.pushNamed('deviceInfo')),
        AppListTile(
            title: 'mvp.learning_stats'.tr(),
            leading: const Icon(Icons.analytics_outlined),
            onTap: () => context.pushNamed('learningStats')),
        AppListTile(
            title: 'wave.studentDashboard'.tr(),
            leading: const Icon(Icons.dashboard_outlined),
            onTap: () => context.pushNamed('studentDashboard')),
        AppListTile(
            title: 'wave.examCenter'.tr(),
            leading: const Icon(Icons.assignment_outlined),
            onTap: () => context.pushNamed('examCenter')),
        AppListTile(
            title: 'wave.studyTools'.tr(),
            leading: const Icon(Icons.style_outlined),
            onTap: () => context.pushNamed('studyTools')),
        AppListTile(
            title: 'mvp.my_certificates'.tr(),
            leading: const Icon(Icons.workspace_premium_outlined),
            onTap: () => context.pushNamed('myCertificates')),
        AppListTile(
            title: 'mvp.purchase_history'.tr(),
            leading: const Icon(Icons.receipt_long_outlined),
            onTap: () => context.pushNamed('purchaseHistory')),
        AppListTile(
            title: 'mvp.account_settings'.tr(),
            leading: const Icon(Icons.settings_outlined),
            onTap: () => context.pushNamed('accountSettings')),
        AppListTile(
            title: 'mvp.help_support'.tr(),
            leading: const Icon(Icons.help_outline),
            onTap: () => context.pushNamed('helpSupport')),
        AppListTile(
            title: 'medical.saved'.tr(),
            leading: const Icon(Icons.bookmark_outline),
            onTap: () =>
                context.read<CourseBloc>().add(const CourseTabChanged(3))),
        AppListTile(
            title: 'medical.notifications'.tr(),
            leading: const Icon(Icons.notifications_none),
            onTap: () => context.pushNamed('notifications')),
        AppListTile(
            title: 'medical.sign_in'.tr(),
            leading: const Icon(Icons.login),
            onTap: () => context.push(AppRoutes.login)),
      ]);
}
