import 'package:fpdart/fpdart.dart';

import '../../../../services/api/api_contract.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../services/api/backend_api_client.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/course_entitlement.dart';
import '../../domain/repositories/candidate_backend_repository.dart';

class ApiCandidateBackendRepository implements CandidateBackendRepository {
  const ApiCandidateBackendRepository(this.client);

  final BackendApiClient client;

  @override
  FutureEither<CandidateBackendSnapshot> loadCandidate() async {
    final profile =
        await client.request('GET', ApiContract.profile, decode: apiData);
    final profileFailure = profile.getLeft().toNullable();
    if (profileFailure != null) return left(profileFailure);
    final allEntitlements = <ApiCourseEntitlementDto>[];
    var page = 1;
    while (true) {
      final entitlements = await client.request(
        'GET',
        ApiContract.entitlements,
        decode: (body) => ApiPage.parse(body, ApiCourseEntitlementDto.fromJson),
        query: {'page': page, 'per_page': 100},
      );
      final failure = entitlements.getLeft().toNullable();
      if (failure != null) return left(failure);
      final result = entitlements.getRight().toNullable()!;
      if (result.currentPage != page || result.lastPage < page) {
        return left(const ServerFailure('Invalid entitlement pagination.'));
      }
      allEntitlements.addAll(result.items);
      if (page >= result.lastPage) break;
      page++;
    }
    try {
      return right(
          _snapshot(profile.getRight().toNullable()!, allEntitlements));
    } catch (error, stack) {
      return left(Failure.fromException(error, stack));
    }
  }

  @override
  FutureEither<CandidateBackendSnapshot> updateProfile(
      {required String name,
      required String phone,
      required String education}) async {
    final updated = await client.request('PATCH', ApiContract.profile,
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'education': education.trim()
        },
        decode: apiData);
    final failure = updated.getLeft().toNullable();
    if (failure != null) return left(failure);
    return loadCandidate();
  }

  CandidateBackendSnapshot _snapshot(
      Map<String, Object?> profile, List<ApiCourseEntitlementDto> records) {
    final name = profile['name'];
    final email = profile['email'];
    final firstLogin = profile['is_newly_registered'];
    final complete = profile['profile_complete'];
    if (name is! String ||
        email is! String ||
        firstLogin is! bool ||
        complete is! bool) {
      throw const ServerFailure('Invalid candidate profile response.');
    }
    final entitlements = <String, CourseEntitlement>{};
    for (final record in records) {
      final status = switch (record.status) {
        'active' => CourseEntitlementStatus.active,
        'expired' => CourseEntitlementStatus.expired,
        'revoked' => CourseEntitlementStatus.revoked,
        'suspended' => CourseEntitlementStatus.suspended,
        _ => throw const ServerFailure('Unknown course entitlement status.'),
      };
      entitlements[record.courseId] = CourseEntitlement(
        courseId: record.courseId,
        activatedAt: record.activatedAt,
        expiresAt: record.expiresAt,
        status: status,
      );
    }
    return CandidateBackendSnapshot(
      name: name,
      email: email,
      phone: profile['phone'] is String ? profile['phone'] as String : '',
      education:
          profile['education'] is String ? profile['education'] as String : '',
      verificationStatus:
          !firstLogin && complete ? 'approved' : 'profile_incomplete',
      assignedLevel: profile['assigned_level'] is int
          ? profile['assigned_level'] as int
          : null,
      entitlements: entitlements,
    );
  }
}
