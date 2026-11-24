import 'dart:async';

import '../../imports/imports.dart';
import '../../features/auth/data/datasources/laravel_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_bloc.dart';
import '../../features/auth/presentation/providers/change_password_cubit.dart';
import '../../features/auth/presentation/providers/initial_password_cubit.dart';
import '../../features/auth/presentation/providers/login_cubit.dart';
import '../../features/auth/presentation/providers/session_bloc.dart';
import '../../features/courses/data/repositories/mock_course_repository.dart';
import '../../features/courses/presentation/bloc/course_bloc.dart';
import '../../features/learning/data/repositories/mock_learning_repository.dart';
import '../../features/learning/presentation/bloc/learning_bloc.dart';
import '../../features/profile/presentation/bloc/profile_cubit.dart';
import '../../features/study/presentation/bloc/study_cubit.dart';
import '../../features/dental/presentation/bloc/candidate_cubit.dart';
import '../../features/dental/presentation/bloc/candidate_api_cubit.dart';
import '../../features/profile/presentation/bloc/notification_preferences_cubit.dart';
import '../../features/profile/presentation/bloc/account_requests_cubit.dart';
import '../../features/settings/presentation/bloc/theme_cubit.dart';
import '../../features/profile/domain/repositories/account_requests_repository.dart';
import '../../features/profile/data/repositories/api_account_requests_repository.dart';
import '../../features/profile/data/repositories/demo_account_requests_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/data/repositories/api_profile_repository.dart';
import '../../features/profile/data/repositories/mock_profile_repository.dart';
import '../../features/profile/presentation/bloc/candidate_profile_cubit.dart';
import '../../features/dental/data/repositories/api_candidate_backend_repository.dart';
import '../../features/dental/domain/repositories/candidate_backend_repository.dart';
import '../../services/api/backend_api_client.dart';
import '../../services/api/api_runtime.dart';
import '../../services/api/candidate_api_gateway.dart';
import '../../services/mock/mock_api.dart';
import '../../features/dental/domain/repositories/academy_repositories.dart';
import '../../features/dental/data/repositories/api_academy_repositories.dart';
import '../../features/dental/data/repositories/mock_academy_repositories.dart';
import '../../features/dental/data/repositories/pending_academy_repositories.dart';
import '../../features/dental/presentation/bloc/announcements_cubit.dart';
import '../../features/dental/presentation/bloc/account_setup_cubit.dart';
import '../../features/dental/presentation/bloc/my_learning_cubit.dart';
import '../../features/dental/presentation/bloc/lecture_attachments_cubit.dart';
import '../../features/dental/presentation/bloc/comments_cubit.dart';
import '../../features/dental/presentation/bloc/discussions_cubit.dart';
import '../../features/dental/presentation/bloc/assessment_cubit.dart';
import '../../features/dental/presentation/bloc/certificates_cubit.dart';
import '../../features/dental/presentation/bloc/notifications_cubit.dart';
import '../../features/dental/presentation/bloc/device_session_cubit.dart';
import '../../features/assessments/domain/repositories/assessment_repository.dart';
import '../../features/assessments/data/repositories/api_assessment_repository.dart';

/// True when the app should read fixtures instead of calling the API.
///
/// `ApiRuntime` already refuses mock mode in release builds, and [MockApi]
/// fails closed as a second guard.
bool _mock(BuildContext context) =>
    AppConfig.apiRuntime.mode == ApiRuntimeMode.mock;

/// A wrapper to initialize the chosen State Management library.
class StateWrapper extends StatelessWidget {
  final Widget child;
  final AuthRepository? authRepository;
  final ThemeMode initialThemeMode;

  const StateWrapper({
    super.key,
    required this.child,
    this.authRepository,
    this.initialThemeMode = ThemeMode.light,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          // Sign-in is Laravel only. Firebase Auth is no longer part of the
          // login or session flow.
          create: (_) =>
              authRepository ??
              AuthRepositoryImpl(remoteDataSource: LaravelAuthDataSource()),
        ),
        RepositoryProvider<BackendApiClient>(create: (_) => BackendApiClient()),
        RepositoryProvider<AssessmentRepository>(
          create: (context) =>
              ApiAssessmentRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<CandidateApiGateway>(
            create: (context) =>
                CandidateApiGateway(context.read<BackendApiClient>())),
        RepositoryProvider<CandidateBackendRepository>(
          create: (context) =>
              ApiCandidateBackendRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<AccountRequestsRepository>(
          create: (context) => AppConfig.apiRuntime.mode == ApiRuntimeMode.mock
              ? const DemoAccountRequestsRepository()
              : ApiAccountRequestsRepository(
                  context.read<CandidateApiGateway>()),
        ),
        // Features built against the proposed contract. Mock implementations
        // serve `assets/mock_api/*.json`; swapping to Laravel is a config
        // change (API_MODE/API_BASE_URL), not a code change.
        RepositoryProvider<MockApi>(create: (_) => MockApi()),
        RepositoryProvider<ProfileRepository>(
          create: (context) => _mock(context)
              ? MockProfileRepository(context.read<MockApi>())
              : ApiProfileRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<AccountRepository>(
          create: (context) => _mock(context)
              ? MockAccountRepository(context.read<MockApi>())
              : ApiAccountRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<LearningCatalogRepository>(
          create: (context) => _mock(context)
              ? MockLearningCatalogRepository(context.read<MockApi>())
              : ApiLearningCatalogRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<LectureAttachmentsRepository>(
          create: (context) => _mock(context)
              ? MockLectureAttachmentsRepository(context.read<MockApi>())
              : ApiLectureAttachmentsRepository(
                  context.read<BackendApiClient>()),
        ),
        RepositoryProvider<CommentsRepository>(
          create: (context) => _mock(context)
              ? MockCommentsRepository(context.read<MockApi>())
              : ApiCommentsRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<DiscussionsRepository>(
          create: (context) => _mock(context)
              ? MockDiscussionsRepository(context.read<MockApi>())
              : ApiDiscussionsRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<AssessmentsRepository>(
          create: (context) => _mock(context)
              ? MockAssessmentsRepository(context.read<MockApi>())
              : ApiAssessmentsRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<CertificatesRepository>(
          create: (context) => _mock(context)
              ? MockCertificatesRepository(context.read<MockApi>())
              : ApiCertificatesRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<NotificationsRepository>(
          create: (context) => _mock(context)
              ? MockNotificationsRepository(context.read<MockApi>())
              : ApiNotificationsRepository(context.read<BackendApiClient>()),
        ),
        RepositoryProvider<LectureAskRepository>(
          create: (context) => _mock(context)
              ? MockLectureAskRepository(context.read<MockApi>())
              : ApiLectureAskRepository(context.read<BackendApiClient>()),
        ),
        // Signed off in design, not delivered by the API. Both modes get the
        // same empty-answer repository: there is nothing to serve yet, and a
        // fixture would be content no administrator wrote.
        RepositoryProvider<AnnouncementsRepository>(
          create: (_) => const PendingAnnouncementsRepository(),
        ),
        RepositoryProvider<DeviceRepository>(
          create: (context) => _mock(context)
              ? MockDeviceRepository(context.read<MockApi>())
              : ApiDeviceRepository(context.read<BackendApiClient>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(initialThemeMode: initialThemeMode),
            lazy: false,
          ),
          BlocProvider<SessionBloc>(
            create: (context) => SessionBloc(
              repository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              repository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider<LoginCubit>(
            create: (context) => LoginCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<InitialPasswordCubit>(
            create: (context) =>
                InitialPasswordCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<ChangePasswordCubit>(
            create: (context) =>
                ChangePasswordCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<CourseBloc>(
            create: (_) => CourseBloc(const MockCourseRepository()),
          ),
          BlocProvider<LearningBloc>(
            create: (_) => LearningBloc(
                const MockLearningRepository(), const MockCourseRepository()),
          ),
          BlocProvider<ProfileCubit>(create: (_) => ProfileCubit()),
          BlocProvider<CandidateProfileCubit>(
            create: (context) =>
                CandidateProfileCubit(context.read<ProfileRepository>()),
          ),
          BlocProvider<AccountRequestsCubit>(
            create: (context) => AccountRequestsCubit(
              repository: context.read<AccountRequestsRepository>(),
              demo: AppConfig.apiRuntime.mode == ApiRuntimeMode.mock,
            ),
          ),
          BlocProvider<StudyCubit>(create: (_) => StudyCubit()),
          BlocProvider<CandidateCubit>(
            create: (context) => CandidateCubit(
                backendRepository: context.read<CandidateBackendRepository>()),
          ),
          BlocProvider<CandidateApiCubit>(
            create: (context) =>
                CandidateApiCubit(context.read<CandidateApiGateway>()),
          ),
          BlocProvider<NotificationPreferencesCubit>(
              create: (context) => NotificationPreferencesCubit(
                  gateway: context.read<CandidateApiGateway>(),
                  mode: AppConfig.apiRuntime.mode)),
          BlocProvider<AccountSetupCubit>(
            create: (context) =>
                AccountSetupCubit(context.read<AccountRepository>()),
          ),
          BlocProvider<MyLearningCubit>(
            create: (context) =>
                MyLearningCubit(context.read<LearningCatalogRepository>()),
          ),
          BlocProvider<LectureAttachmentsCubit>(
            create: (context) => LectureAttachmentsCubit(
                context.read<LectureAttachmentsRepository>()),
          ),
          BlocProvider<CommentsCubit>(
            create: (context) =>
                CommentsCubit(context.read<CommentsRepository>()),
          ),
          BlocProvider<DiscussionsCubit>(
            create: (context) =>
                DiscussionsCubit(context.read<DiscussionsRepository>()),
          ),
          BlocProvider<AssessmentCubit>(
            create: (context) =>
                AssessmentCubit(context.read<AssessmentsRepository>()),
          ),
          BlocProvider<CertificatesCubit>(
            create: (context) =>
                CertificatesCubit(context.read<CertificatesRepository>()),
          ),
          BlocProvider<NotificationsCubit>(
            create: (context) =>
                NotificationsCubit(context.read<NotificationsRepository>()),
          ),
          BlocProvider<AnnouncementsCubit>(
            create: (context) =>
                AnnouncementsCubit(context.read<AnnouncementsRepository>()),
          ),
          BlocProvider<DeviceSessionCubit>(
            create: (context) =>
                DeviceSessionCubit(context.read<DeviceRepository>()),
          ),
        ],
        child: BlocListener<SessionBloc, SessionState>(
          listenWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              previous.userOrNull?.id != current.userOrNull?.id,
          listener: (context, state) {
            if (state is SessionAuthenticated) {
              context.read<CandidateApiCubit>().resetForAccountChange();
              context.read<AccountRequestsCubit>().clear();
              if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
                unawaited(context.read<CandidateProfileCubit>().load());
                // `refreshFromBackend()` is deliberately not called here:
                // it reads `/v1/candidate/profile` and
                // `/v1/candidate/entitlements`, neither of which the API
                // serves. The failed load used to leave the candidate in
                // `unregistered`, which locked every tab.
                context.read<NotificationPreferencesCubit>().refreshRemote();
              }
            } else if (state is SessionUnauthenticated ||
                state is SessionExpired) {
              context.read<CandidateCubit>().reset();
              context.read<CandidateApiCubit>().resetForAccountChange();
              context
                  .read<NotificationPreferencesCubit>()
                  .resetForAccountChange();
              context.read<AccountRequestsCubit>().clear();
              context.read<CandidateProfileCubit>().reset();
            }
          },
          child: child,
        ),
      ),
    );
  }
}
