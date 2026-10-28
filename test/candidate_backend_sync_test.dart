import 'package:cources/src/features/dental/domain/course_entitlement.dart';
import 'package:cources/src/features/dental/domain/dental_catalog.dart';
import 'package:cources/src/features/dental/domain/repositories/candidate_backend_repository.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements CandidateBackendRepository {
  _Repository(this.snapshot);
  CandidateBackendSnapshot? snapshot;
  Failure? failure;

  @override
  FutureEither<CandidateBackendSnapshot> loadCandidate() async =>
      failure == null ? right(snapshot!) : left(failure!);

  @override
  FutureEither<CandidateBackendSnapshot> updateProfile(
          {required String name,
          required String phone,
          required String education}) async =>
      failure == null ? right(snapshot!) : left(failure!);
}

void main() {
  final foundations = DentalCatalog.module('foundations')!;
  final assessment = DentalCatalog.module('assessment')!;
  test('server entitlement cannot open local demo content in real flow',
      () async {
    final repo = _Repository(CandidateBackendSnapshot(
      name: 'Amina',
      email: 'amina@example.test',
      verificationStatus: 'approved',
      assignedLevel: 1,
      entitlements: {
        'foundations': CourseEntitlement(
            courseId: 'foundations', activatedAt: DateTime.utc(2026, 1, 1)),
      },
    ));
    final cubit = CandidateCubit(backendRepository: repo);
    addTearDown(cubit.close);
    await cubit.refreshFromBackend();
    expect(cubit.state.entitlementStatus('foundations'),
        CourseEntitlementStatus.active);
    expect(cubit.state.canAccessCourse(foundations), isFalse);
    expect(cubit.state.canAccessCourse(assessment), isFalse);
  });

  test('failed refresh clears previously loaded entitlements', () async {
    final repo = _Repository(CandidateBackendSnapshot(
      name: 'Amina',
      email: 'amina@example.test',
      verificationStatus: 'approved',
      assignedLevel: 1,
      entitlements: {
        'foundations': CourseEntitlement(
            courseId: 'foundations', activatedAt: DateTime.utc(2026, 1, 1)),
      },
    ));
    final cubit = CandidateCubit(backendRepository: repo);
    addTearDown(cubit.close);
    await cubit.refreshFromBackend();
    expect(cubit.state.entitlementStatus('foundations'),
        CourseEntitlementStatus.active);
    expect(cubit.state.canAccessCourse(foundations), isFalse);
    repo.failure = const ForbiddenFailure('Server denied access');
    await cubit.refreshFromBackend();
    expect(cubit.state.entitlements, isEmpty);
    expect(cubit.state.canAccessCourse(foundations), isFalse);
    expect(cubit.state.backendRequest.isFailure, isTrue);
  });

  test('unknown verification status cannot grant privileges', () async {
    final repo = _Repository(const CandidateBackendSnapshot(
      name: 'Amina',
      email: 'amina@example.test',
      verificationStatus: 'unexpected',
      assignedLevel: 1,
      entitlements: {},
    ));
    final cubit = CandidateCubit(backendRepository: repo);
    addTearDown(cubit.close);
    await cubit.refreshFromBackend();
    expect(cubit.state.canBrowseLevel(1), isFalse);
    expect(cubit.state.backendRequest.isFailure, isTrue);
  });
}
