import 'package:cources/src/features/courses/data/repositories/mock_course_repository.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/home/presentation/screens/home_page.dart';
import 'package:cources/src/features/learning/data/repositories/mock_learning_repository.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

void main() {
  testWidgets('guest course tabs, category filter and saved state work',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final bloc = CourseBloc(const MockCourseRepository());
    final learningBloc = LearningBloc(
        const MockLearningRepository(), const MockCourseRepository());
    final profileCubit = ProfileCubit();
    final candidateCubit = CandidateCubit();
    final studyCubit = StudyCubit();
    addTearDown(bloc.close);
    addTearDown(learningBloc.close);
    addTearDown(profileCubit.close);
    addTearDown(candidateCubit.close);
    addTearDown(studyCubit.close);
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: learningBloc),
          BlocProvider.value(value: profileCubit),
          BlocProvider.value(value: candidateCubit),
          BlocProvider.value(value: studyCubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            theme: buildLightTheme(primaryColorHex: '#12304A'),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: const LegacyCatalogScreen(),
          ),
        ),
      ),
    ));
    await settleLocalization(tester);
    expect(find.text('Master key academy Platform'), findsOneWidget);

    bloc.add(const CourseTabChanged(1));
    await tester.pumpAndSettle();
    expect(find.text('Choose your course'), findsOneWidget);
    bloc.add(const CourseCategoryChanged('Cardiology'));
    await tester.pumpAndSettle();
    expect(find.text('Clinical Cardiology Basics'), findsOneWidget);
    expect(find.text('Human Anatomy Essentials'), findsNothing);

    bloc.add(const CourseSavedToggled('cardiology'));
    bloc.add(const CourseTabChanged(3));
    await tester.pumpAndSettle();
    expect(find.text('Clinical Cardiology Basics'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
