import '../../imports/imports.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_bloc.dart';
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
import '../../features/profile/domain/repositories/account_requests_repository.dart';
import '../../features/profile/data/repositories/api_account_requests_repository.dart';
import '../../features/profile/data/repositories/demo_account_requests_repository.dart';
import '../../features/dental/data/repositories/api_candidate_backend_repository.dart';
import '../../features/dental/domain/repositories/candidate_backend_repository.dart';
import '../../services/api/backend_api_client.dart';
import '../../services/api/api_runtime.dart';
import '../../services/api/candidate_api_gateway.dart';

/// A wrapper to initialize the chosen State Management library.
class StateWrapper extends StatelessWidget {
  final Widget child;
  final AuthRepository? authRepository;

  const StateWrapper({
    super.key,
    required this.child,
    this.authRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
            create: (_) => authRepository ?? AuthRepositoryImpl()),
        RepositoryProvider<BackendApiClient>(create: (_) => BackendApiClient()),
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
      ],
      child: MultiBlocProvider(
        providers: [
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
          BlocProvider<CourseBloc>(
            create: (_) => CourseBloc(const MockCourseRepository()),
          ),
          BlocProvider<LearningBloc>(
            create: (_) => LearningBloc(
                const MockLearningRepository(), const MockCourseRepository()),
          ),
          BlocProvider<ProfileCubit>(create: (_) => ProfileCubit()),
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
                context.read<CandidateCubit>().refreshFromBackend();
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
            }
          },
          child: child,
        ),
      ),
    );
  }
}
