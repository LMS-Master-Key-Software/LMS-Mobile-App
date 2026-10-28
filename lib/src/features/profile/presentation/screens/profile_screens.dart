import 'package:cources/src/imports/imports.dart';
import '../../../auth/presentation/providers/auth_bloc.dart';
import '../../../auth/presentation/providers/session_bloc.dart';
import '../../../auth/presentation/widgets/auth_error_banner.dart';
import '../../../courses/presentation/bloc/course_bloc.dart';
import '../../../learning/presentation/bloc/learning_bloc.dart';
import '../../../learning/presentation/widgets/medical_ui.dart';
import '../bloc/profile_cubit.dart';
import '../../../dental/presentation/bloc/candidate_cubit.dart';
import '../../../study/presentation/bloc/study_cubit.dart';
import '../bloc/account_requests_cubit.dart';
import '../../domain/repositories/account_requests_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final user = context.read<SessionBloc>().state.userOrNull;
    controller = TextEditingController(
      text: user?.name ?? context.read<ProfileCubit>().state,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final session = context.read<SessionBloc>().state;
    if (session.isAuthenticated) {
      context
          .read<AuthBloc>()
          .add(UpdateProfileRequested(name: controller.text.trim()));
      return;
    }

    context.read<ProfileCubit>().updateName(controller.text);
    showGlobalToast(message: 'mvp.profile_saved'.tr(), status: 'success');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select((AuthBloc bloc) =>
        bloc.state.isLoadingFor(AuthOperation.updateProfile));
    final failure = switch (context.watch<AuthBloc>().state) {
      AuthFailure(operation: AuthOperation.updateProfile, :final failure) =>
        failure.message,
      _ => null,
    };

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, next) => next is AuthSuccess,
      listener: (context, state) {
        if (state
            case AuthSuccess(
              operation: AuthOperation.updateProfile,
              :final user,
              :final message,
            )) {
          if (user?.name != null) {
            context.read<ProfileCubit>().updateName(user!.name!);
          }
          showGlobalToast(
            message: message ?? 'auth.profile_updated'.tr(),
            status: 'success',
          );
          context.pop();
        }
      },
      child: MedicalScreen(title: 'mvp.edit_profile'.tr(), children: [
        AuthErrorBanner(message: failure),
        Form(
          key: _formKey,
          child: AppTextField(
            controller: controller,
            enabled: !loading,
            label: 'mvp.display_name'.tr(),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'mvp.name_required'.tr()
                : null,
          ),
        ),
        AppButton(
          label: 'mvp.save_changes'.tr(),
          isFullWidth: true,
          isLoading: loading,
          onPressed: loading ? null : _save,
        ),
        Text(
          'mvp.profile_server_notice'.tr(),
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ]),
    );
  }
}

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionBloc>().state;
    final user = session.userOrNull;
    final verificationLabel = switch (user?.emailVerified) {
      true => 'auth.email_verified'.tr(),
      false => 'auth.email_unverified'.tr(),
      null => 'auth.email_verification_unknown'.tr(),
    };
    final verificationColor = switch (user?.emailVerified) {
      true => context.appColors.success,
      false => context.colors.error,
      null => context.colors.onSurfaceVariant,
    };

    return MedicalScreen(title: 'mvp.account_settings'.tr(), children: [
      if (user != null)
        MedicalPanel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MedicalHeading((user.name?.trim().isNotEmpty ?? false)
              ? user.name!
              : 'medical.guest_student'.tr()),
          Text(user.email),
          SizedBox(height: AppSpacing.xs),
          Text(
            verificationLabel,
            style: context.textTheme.bodySmall?.copyWith(
              color: verificationColor,
            ),
          ),
        ])),
      if (user?.requiresEmailVerification ?? false)
        MedicalPanel(
            child: AppListTile(
                title: 'auth.verify_email_title'.tr(),
                subtitle: 'auth.verify_email_required'.tr(),
                leading: const Icon(Icons.mark_email_unread_outlined),
                onTap: () => context.push(
                      Uri(
                        path: AppRoutes.verifyEmail,
                        queryParameters: {
                          'email': user!.email,
                          'from': AppRoutes.accountSettings,
                        },
                      ).toString(),
                    ))),
      MedicalPanel(
          child: AppListTile(
              title: 'dental.profileCompletion'.tr(),
              leading: const Icon(Icons.badge_outlined),
              onTap: () => context.pushNamed('candidateProfile'))),
      MedicalPanel(
          child: AppListTile(
              title: 'dental.deviceInfo'.tr(),
              leading: const Icon(Icons.phonelink_lock_outlined),
              onTap: () => context.pushNamed('deviceInfo'))),
      MedicalPanel(
          child: AppListTile(
              title: 'wave.reminderPreferences'.tr(),
              leading: const Icon(Icons.notifications_active_outlined),
              onTap: () => context.pushNamed('notificationSettings'))),
      MedicalPanel(
          child: AppListTile(
              title: 'account.about'.tr(),
              leading: const Icon(Icons.info_outline),
              onTap: () => context.pushNamed('about'))),
      MedicalPanel(
          child: AppListTile(
              title: 'account.delete'.tr(),
              leading: const Icon(Icons.person_remove_outlined),
              onTap: () => context.pushNamed('accountDeletion'))),
      MedicalPanel(
          child: AppListTile(
              title: 'auth.change_password_title'.tr(),
              subtitle: 'auth.change_password_subtitle'.tr(),
              leading: const Icon(Icons.lock_reset_outlined),
              onTap: () => context.pushNamed('changePassword'))),
      MedicalPanel(
          child: AppListTile(
              title: 'mvp.view_onboarding'.tr(),
              subtitle: 'mvp.view_onboarding_subtitle'.tr(),
              leading: const Icon(Icons.auto_stories_outlined),
              onTap: () => context.push(
                    Uri(
                      path: AppRoutes.onboarding,
                      queryParameters: {
                        'replay': '1',
                        'from': AppRoutes.accountSettings,
                      },
                    ).toString(),
                  ))),
      MedicalPanel(
          child: AppListTile(
              title: 'mvp.logout'.tr(),
              leading: const Icon(Icons.logout),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                            title: Text('mvp.logout'.tr()),
                            content: Text('mvp.logout_confirm'.tr()),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: Text('mvp.cancel'.tr())),
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: Text('mvp.logout'.tr()))
                            ]));
                if (confirmed != true || !context.mounted) return;
                context.read<LearningBloc>().add(const LearningSessionReset());
                context.read<CourseBloc>().add(const CourseSessionReset());
                context.read<ProfileCubit>().reset();
                context.read<CandidateCubit>().reset();
                context.read<StudyCubit>().reset();
                if (context.read<SessionBloc>().state.isAuthenticated ||
                    context.read<SessionBloc>().state.isEmailUnverified) {
                  context
                      .read<SessionBloc>()
                      .add(const SessionLogoutRequested());
                }
                context.go(AppRoutes.login);
              })),
    ]);
  }
}

class AuthRequiredScreen extends StatelessWidget {
  const AuthRequiredScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'mvp.sign_in_to_sync'.tr(), children: [
        MedicalEmpty(
            icon: Icons.person_outline,
            title: 'mvp.account_required'.tr(),
            message: 'mvp.account_required_body'.tr()),
        AppButton(
            label: 'medical.sign_in'.tr(),
            isFullWidth: true,
            onPressed: () => context.push(AppRoutes.login)),
        AppButton(
            label: 'mvp.continue_guest'.tr(),
            variant: ButtonVariant.outline,
            isFullWidth: true,
            onPressed: () => context.pop()),
      ]);
}

class LearningStatsScreen extends StatelessWidget {
  const LearningStatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<LearningBloc>().state;
    final courses = context.read<CourseBloc>().state.courses;
    final completed = courses.where(state.certificateEligible).length;
    final lessons = state.completedLessons.values
        .fold<int>(0, (sum, set) => sum + set.length);
    return MedicalScreen(title: 'mvp.learning_stats'.tr(), children: [
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('mvp.enrolled_courses'.tr()),
        Text('${state.enrolledIds.length}',
            style: context.textTheme.headlineMedium)
      ])),
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('mvp.lessons_completed'.tr()),
        Text('$lessons', style: context.textTheme.headlineMedium)
      ])),
      MedicalPanel(
          child: Column(children: [
        MedicalHeading('mvp.eligible_certificates'.tr()),
        Text('$completed', style: context.textTheme.headlineMedium)
      ])),
      Text('mvp.demo_profile_notice'.tr(), style: context.textTheme.bodySmall),
    ]);
  }
}

class PurchaseHistoryScreen extends StatelessWidget {
  const PurchaseHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<LearningBloc>().state;
    final courses = context.read<CourseBloc>().state.courses;
    return MedicalScreen(title: 'mvp.purchase_history'.tr(), children: [
      Text('mvp.mock_payment_notice'.tr(), style: context.textTheme.bodySmall),
      if (state.purchases.isEmpty)
        MedicalEmpty(
            icon: Icons.receipt_long_outlined,
            title: 'mvp.no_purchases'.tr(),
            message: 'mvp.no_purchases_body'.tr()),
      for (final purchase in state.purchases)
        MedicalPanel(
            child: AppListTile(
                title: courses
                        .where((c) => c.id == purchase.courseId)
                        .firstOrNull
                        ?.title ??
                    purchase.courseId,
                subtitle:
                    '\$${purchase.price} DEMO · ${purchase.placedAt.year}-${purchase.placedAt.month.toString().padLeft(2, '0')}-${purchase.placedAt.day.toString().padLeft(2, '0')}',
                leading: const Icon(Icons.receipt_outlined),
                onTap: () => context.pushNamed('curriculum',
                    pathParameters: {'id': purchase.courseId}))),
    ]);
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'mvp.help_support'.tr(), children: [
        MedicalPanel(
            child: AppListTile(
                title: 'account.about'.tr(),
                leading: const Icon(Icons.info_outline),
                onTap: () => context.pushNamed('about'))),
        MedicalPanel(
            child: AppListTile(
                title: 'mvp.faq'.tr(),
                leading: const Icon(Icons.help_outline),
                onTap: () => context.pushNamed('faq'))),
        MedicalPanel(
            child: AppListTile(
                title: 'mvp.contact_support'.tr(),
                leading: const Icon(Icons.mail_outline),
                onTap: () => context.pushNamed('contactSupport'))),
      ]);
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      MedicalScreen(title: 'mvp.faq'.tr(), children: [
        for (final item in [
          ('dental.faqAccess'.tr(), 'dental.faqAccessAnswer'.tr()),
          ('dental.faqDocument'.tr(), 'dental.faqDocumentAnswer'.tr()),
          ('dental.faqDevice'.tr(), 'dental.faqDeviceAnswer'.tr()),
          ('dental.faqVideo'.tr(), 'dental.faqVideoAnswer'.tr()),
        ])
          MedicalPanel(
              child: ExpansionTile(title: Text(item.$1), children: [
            Padding(
                padding: EdgeInsets.all(AppSpacing.md), child: Text(item.$2))
          ])),
      ]);
}

class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen(
      {super.key,
      this.deletionRequest = false,
      this.deviceResetRequest = false});
  final bool deletionRequest;
  final bool deviceResetRequest;
  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  late final TextEditingController controller;
  @override
  void initState() {
    super.initState();
    context.read<AccountRequestsCubit>().clear();
    controller = TextEditingController(
        text: widget.deletionRequest
            ? 'account.delete_request_text'.tr()
            : widget.deviceResetRequest
                ? 'account.device_reset_request_text'.tr()
                : null);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<AccountRequestsCubit>();
    final request = requests.state;
    final loading = request is RequestLoading<AccountRequestReceipt>;
    final receipt =
        request is RequestSuccess<AccountRequestReceipt> ? request.data : null;
    final submitted = receipt != null;
    return MedicalScreen(title: 'mvp.contact_support'.tr(), children: [
      if (submitted)
        MedicalEmpty(
            icon: Icons.check_circle_outline,
            title: (receipt.isDemo
                    ? 'mvp.demo_request_saved'
                    : 'mvp.support_request_sent')
                .tr(),
            message: [
              (receipt.isDemo
                      ? 'mvp.no_support_backend'
                      : 'mvp.support_request_review')
                  .tr(),
              if (receipt.requestId case final id?)
                '${'mvp.requestId'.tr()}: $id',
              if (!receipt.isDemo)
                '${'mvp.requestStatus'.tr()}: ${receipt.status}',
            ].join('\n'))
      else ...[
        if (requests.demo)
          Text('mvp.no_support_backend'.tr(),
              style: context.textTheme.bodySmall),
        if (request case RequestFailure<AccountRequestReceipt>(:final failure))
          MedicalEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'mvp.support_request_failed'.tr(),
              message: failure.message),
        AppTextField(
            controller: controller,
            label: 'mvp.your_message'.tr(),
            enabled: !loading,
            maxLines: 5),
        AppButton(
            label: (requests.demo
                    ? 'mvp.save_demo_request'
                    : 'mvp.send_support_request')
                .tr(),
            isLoading: loading,
            isFullWidth: true,
            onPressed: loading ? null : _submit),
      ],
    ]);
  }

  void _submit() {
    final message = controller.text.trim();
    if (message.isEmpty) {
      showGlobalToast(message: 'mvp.message_required'.tr(), status: 'error');
      return;
    }
    final requests = context.read<AccountRequestsCubit>();
    if (widget.deviceResetRequest) {
      requests.requestDeviceReset(message);
    } else {
      requests.submitSupport(
          widget.deletionRequest ? 'account_deletion_request' : 'support',
          message);
    }
  }
}
